-- ======================================================
-- PriceTrackingDB — Master Architecture Migration
-- Versiyon: v3.0
-- Tarih: 2026-04-04
-- ======================================================

-- =====================================
-- 1. PRODUCTS — StockStatus & SiteName
-- =====================================
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Products') AND name = 'StockStatus')
    ALTER TABLE Products ADD StockStatus NVARCHAR(50) DEFAULT 'InStock';

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Products') AND name = 'SiteName')
    ALTER TABLE Products ADD SiteName NVARCHAR(100) NULL;

-- =====================================
-- 2. USERS — FcmToken & WebPushSubscription
-- =====================================
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'FcmToken')
    ALTER TABLE Users ADD FcmToken NVARCHAR(MAX) NULL;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'WebPushSubscription')
    ALTER TABLE Users ADD WebPushSubscription NVARCHAR(MAX) NULL;

-- =====================================
-- 3. USERTRACKEDITEMS — NotificationCooldown
-- =====================================
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('UserTrackedItems') AND name = 'NotificationCooldownHours')
    ALTER TABLE UserTrackedItems ADD NotificationCooldownHours INT DEFAULT 24;

-- =====================================
-- 4. PRICEHISTORY — Performans Indeksi
-- Çok büyüyecek bu tablo; ProductID + RecordDate üzerine index kritik
-- =====================================
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_PriceHistory_Product_Date' AND object_id = OBJECT_ID('PriceHistory'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_PriceHistory_Product_Date
    ON PriceHistory (ProductID ASC, RecordDate DESC);
END

-- =====================================
-- 5. sp_UpdateProductPrice — MASTER Versiyon
-- Yeni: StockStatus takibi + Notification spam koruması (cooldown)
-- =====================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'sp_UpdateProductPrice') AND type = 'P')
    DROP PROCEDURE sp_UpdateProductPrice;
GO

CREATE PROCEDURE sp_UpdateProductPrice
    @ProductID    INT,
    @NewPrice     DECIMAL(18, 2),
    @NewName      NVARCHAR(MAX)  = NULL,
    @NewImage     NVARCHAR(MAX)  = NULL,
    @NewSeller    NVARCHAR(MAX)  = NULL,
    @NewStock     NVARCHAR(50)   = 'InStock'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @OldPrice   DECIMAL(18, 2);
    DECLARE @OldStock   NVARCHAR(50);
    DECLARE @ActualName NVARCHAR(MAX);

    -- Mevcut durumu al
    SELECT 
        @OldPrice   = CurrentPrice,
        @OldStock   = ISNULL(StockStatus, 'InStock'),
        @ActualName = ProductName
    FROM Products 
    WHERE ProductID = @ProductID;

    -- =====================================
    -- 1. Ürün tablosunu güncelle
    -- =====================================
    UPDATE Products SET
        CurrentPrice = @NewPrice,
        ProductName  = ISNULL(@NewName,   ProductName),
        ImageURL     = ISNULL(@NewImage,  ImageURL),
        SellerName   = ISNULL(@NewSeller, SellerName),
        StockStatus  = @NewStock,
        LastUpdated  = GETDATE()
    WHERE ProductID = @ProductID;

    -- =====================================
    -- 2. Fiyat değişimi → Geçmişe kaydet
    -- =====================================
    IF @OldPrice IS NULL OR ABS(@OldPrice - @NewPrice) > 0.01
    BEGIN
        INSERT INTO PriceHistory (ProductID, Price, RecordDate)
        VALUES (@ProductID, @NewPrice, GETDATE());
    END

    -- =====================================
    -- 3. Bildirim Mantığı (Spam Korumalı)
    --    Koşul: Fiyat düştü + Hedef altına indi + Cooldown geçti
    -- =====================================
    IF @NewPrice < @OldPrice
    BEGIN
        INSERT INTO Notifications (UserID, ProductID, Title, Message, IsRead, CreatedAt)
        SELECT 
            ut.UserID,
            @ProductID,
            N'Fiyat Düştü! 🎉',
            ISNULL(@NewName, @ActualName) 
                + N' fiyatı ' + CAST(@NewPrice AS NVARCHAR) 
                + N' TL''ye düştü! (Hedef: ' + CAST(ut.TargetPrice AS NVARCHAR) + N' TL)',
            0,
            GETDATE()
        FROM UserTrackedItems ut
        WHERE ut.ProductID = @ProductID
          AND @NewPrice <= ut.TargetPrice
          AND ut.IsNotificationEnabled = 1
          -- Spam koruması: son bildirimden bu yana cooldown süresi geçmiş mi?
          AND (
              ut.LastNotifiedAt IS NULL
              OR DATEDIFF(HOUR, ut.LastNotifiedAt, GETDATE()) >= ISNULL(ut.NotificationCooldownHours, 24)
          );

        -- Son bildirim zamanını güncelle
        UPDATE UserTrackedItems SET
            LastNotifiedAt = GETDATE()
        WHERE ProductID = @ProductID
          AND @NewPrice <= TargetPrice
          AND IsNotificationEnabled = 1
          AND (
              LastNotifiedAt IS NULL
              OR DATEDIFF(HOUR, LastNotifiedAt, GETDATE()) >= ISNULL(NotificationCooldownHours, 24)
          );
    END

    -- =====================================
    -- 4. Stok Durumu Değişimi Bildirimi
    --    Ürün tekrar stoka girdiyse bildir
    -- =====================================
    IF @OldStock <> 'InStock' AND @NewStock = 'InStock'
    BEGIN
        INSERT INTO Notifications (UserID, ProductID, Title, Message, IsRead, CreatedAt)
        SELECT 
            ut.UserID,
            @ProductID,
            N'Ürün Tekrar Stokta! 📦',
            ISNULL(@NewName, @ActualName) + N' ürünü tekrar stoka girdi!',
            0,
            GETDATE()
        FROM UserTrackedItems ut
        WHERE ut.ProductID = @ProductID
          AND ut.IsNotificationEnabled = 1;
    END
END
GO
