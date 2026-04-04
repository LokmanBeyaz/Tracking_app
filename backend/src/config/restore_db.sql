-- ======================================================
-- PriceTrackingDB Geri Yükleme Betiği
-- Bu betik, silinen tabloları ve Stored Procedure'ü 
-- "Master Architect" standartlarında yeniden oluşturur.
-- ======================================================

-- 1. PRODUCTS TABLOSU
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Products]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[Products](
        [ProductID] [int] IDENTITY(1,1) PRIMARY KEY,
        [ProductURL] [nvarchar](max) NOT NULL,
        [ProductName] [nvarchar](max) NOT NULL,
        [SellerName] [nvarchar](max) NULL,
        [ImageURL] [nvarchar](max) NULL,
        [ImageURLs] [nvarchar](max) NULL,
        [CurrentPrice] [decimal](18, 2) NOT NULL,
        [LastUpdated] [datetime] DEFAULT GETDATE()
    )
END

-- 2. USERTRACKEDITEMS TABLOSU
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[UserTrackedItems]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[UserTrackedItems](
        [TrackID] [int] IDENTITY(1,1) PRIMARY KEY,
        [UserID] [int] NOT NULL,
        [ProductID] [int] NOT NULL,
        [TargetPrice] [decimal](18, 2) NOT NULL,
        [Status] [nvarchar](50) DEFAULT 'Tracking',
        [IsNotificationEnabled] [bit] DEFAULT 1,
        [LastNotifiedAt] [datetime] NULL,
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID) ON DELETE CASCADE
    )
END

-- 3. PRICEHISTORY TABLOSU
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[PriceHistory]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[PriceHistory](
        [HistoryID] [int] IDENTITY(1,1) PRIMARY KEY,
        [ProductID] [int] NOT NULL,
        [Price] [decimal](18, 2) NOT NULL,
        [RecordDate] [datetime] DEFAULT GETDATE(),
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID) ON DELETE CASCADE
    )
END

-- 4. NOTIFICATIONS TABLOSU
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Notifications]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[Notifications](
        [NotificationID] [int] IDENTITY(1,1) PRIMARY KEY,
        [UserID] [int] NOT NULL,
        [ProductID] [int] NULL,
        [Title] [nvarchar](max) NOT NULL,
        [Message] [nvarchar](max) NOT NULL,
        [IsRead] [bit] DEFAULT 0,
        [CreatedAt] [datetime] DEFAULT GETDATE(),
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID) ON DELETE SET NULL
    )
END

-- 5. sp_UpdateProductPrice STORED PROCEDURE
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_UpdateProductPrice]') AND type in (N'P', N'PC'))
    DROP PROCEDURE [dbo].[sp_UpdateProductPrice]
GO

CREATE PROCEDURE [dbo].[sp_UpdateProductPrice]
    @ProductID INT,
    @NewPrice DECIMAL(18, 2),
    @NewName NVARCHAR(MAX) = NULL,
    @NewImage NVARCHAR(MAX) = NULL,
    @NewSeller NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @OldPrice DECIMAL(18, 2);
    DECLARE @ActualName NVARCHAR(MAX);

    -- Mevcut fiyatı ve ismi al
    SELECT @OldPrice = CurrentPrice, @ActualName = ProductName 
    FROM Products 
    WHERE ProductID = @ProductID;

    -- 1. Ürün bilgilerini güncelle (Products)
    UPDATE Products
    SET CurrentPrice = @NewPrice,
        ProductName = ISNULL(@NewName, ProductName),
        ImageURL = ISNULL(@NewImage, ImageURL),
        SellerName = ISNULL(@NewSeller, SellerName),
        LastUpdated = GETDATE()
    WHERE ProductID = @ProductID;

    -- 2. Fiyat değiştiyse Geçmiş Kaydı Ekle (PriceHistory)
    -- Çok sık kayıt birikmemesi için sadece fark varsa ekliyoruz
    IF @OldPrice IS NULL OR ABS(@OldPrice - @NewPrice) > 0.01
    BEGIN
        INSERT INTO PriceHistory (ProductID, Price, RecordDate)
        VALUES (@ProductID, @NewPrice, GETDATE());
        
        -- 3. Fiyat Düşüşü Kontrolü ve Bildirim Oluşturma (Notifications)
        -- Sadece fiyat düştüyse ve kullanıcının belirttiği hedefin altındaysa bildir
        INSERT INTO Notifications (UserID, ProductID, Title, Message, IsRead, CreatedAt)
        SELECT 
            ut.UserID, 
            @ProductID, 
            N'Fiyat Düştü! 🎉', 
            ISNULL(@NewName, @ActualName) + N' ürününün fiyatı ' + CAST(@NewPrice AS NVARCHAR) + N' TL''ye düştü! (Hedef: ' + CAST(ut.TargetPrice AS NVARCHAR) + N' TL)',
            0,
            GETDATE()
        FROM UserTrackedItems ut
        WHERE ut.ProductID = @ProductID 
          AND @NewPrice <= ut.TargetPrice
          AND @NewPrice < @OldPrice -- Sadece fiyat düşüşlerinde bildirim gönder
          AND ut.IsNotificationEnabled = 1;
          
        -- Son bildirim tarihini güncelle
        UPDATE UserTrackedItems
        SET LastNotifiedAt = GETDATE()
        WHERE ProductID = @ProductID AND @NewPrice <= TargetPrice AND @NewPrice < @OldPrice;
    END
END
GO
