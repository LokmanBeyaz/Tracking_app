-- ======================================================
-- PriceTrackingDB Geri Yükleme ve Güncelleme Betiği
-- ======================================================

-- 1. PRODUCTS TABLOSU GÜNCELLEMELERİ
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
ELSE
BEGIN
    -- Eksik sütunları ekle
    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Products]') AND name = 'ImageURLs')
        ALTER TABLE [dbo].[Products] ADD [ImageURLs] [nvarchar](max) NULL;
    
    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Products]') AND name = 'SellerName')
        ALTER TABLE [dbo].[Products] ADD [SellerName] [nvarchar](max) NULL;
        
    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Products]') AND name = 'LastUpdated')
        ALTER TABLE [dbo].[Products] ADD [LastUpdated] [datetime] DEFAULT GETDATE();
END

-- 2. USERTRACKEDITEMS TABLOSU GÜNCELLEMELERİ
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
        [CreatedAt] [datetime] DEFAULT GETDATE(),
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID) ON DELETE CASCADE
    )
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[UserTrackedItems]') AND name = 'LastNotifiedAt')
        ALTER TABLE [dbo].[UserTrackedItems] ADD [LastNotifiedAt] [datetime] NULL;
        
    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[UserTrackedItems]') AND name = 'IsNotificationEnabled')
        ALTER TABLE [dbo].[UserTrackedItems] ADD [IsNotificationEnabled] [bit] DEFAULT 1;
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

-- 5. sp_UpdateProductPrice STORED PROCEDURE (DROP & CREATE)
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

    -- 1. Ürün bilgilerini güncelle
    UPDATE Products
    SET CurrentPrice = @NewPrice,
        ProductName = ISNULL(@NewName, ProductName),
        ImageURL = ISNULL(@NewImage, ImageURL),
        SellerName = ISNULL(@NewSeller, SellerName),
        LastUpdated = GETDATE()
    WHERE ProductID = @ProductID;

    -- 2. Fiyat değişimi varsa geçmişe kaydet
    IF @OldPrice IS NULL OR ABS(@OldPrice - @NewPrice) > 0.01
    BEGIN
        INSERT INTO PriceHistory (ProductID, Price, RecordDate)
        VALUES (@ProductID, @NewPrice, GETDATE());
        
        -- 3. Fiyat Düşüşü Bildirimleri
        IF @NewPrice < @OldPrice
        BEGIN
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
              AND ut.IsNotificationEnabled = 1;

            -- Bildirim zamanını güncelle
            UPDATE UserTrackedItems
            SET LastNotifiedAt = GETDATE()
            WHERE ProductID = @ProductID 
              AND @NewPrice <= TargetPrice
              AND IsNotificationEnabled = 1;
        END
    END
END
GO
