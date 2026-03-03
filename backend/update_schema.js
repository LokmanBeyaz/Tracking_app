const sql = require('mssql');
require('dotenv').config();

const config = {
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    server: process.env.DB_SERVER,
    database: process.env.DB_NAME,
    options: {
        encrypt: true,
        trustServerCertificate: true
    }
};

async function updateSchema() {
    try {
        await sql.connect(config);
        console.log("Bağlandı.");

        // Users Tablosuna LastProfileUpdate ekle (Eğer yoksa)
        await sql.query(`
            IF NOT EXISTS (
                SELECT * FROM sys.columns 
                WHERE Name = N'LastProfileUpdate' 
                AND Object_ID = Object_ID(N'dbo.Users')
            )
            BEGIN
                ALTER TABLE dbo.Users ADD LastProfileUpdate DATETIME NULL;
                PRINT 'LastProfileUpdate kolonu Users tablosuna eklendi.';
            END
            ELSE
            BEGIN
                PRINT 'LastProfileUpdate kolonu zaten var.';
            END
        `);

        // Notifications Tablosuna ProductID ekle (Eğer yoksa)
        await sql.query(`
            IF NOT EXISTS (
                SELECT * FROM sys.columns 
                WHERE Name = N'ProductID' 
                AND Object_ID = Object_ID(N'dbo.Notifications')
            )
            BEGIN
                ALTER TABLE dbo.Notifications ADD ProductID INT NULL CONSTRAINT FK_Notifications_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID) ON DELETE CASCADE;
                PRINT 'ProductID kolonu Notifications tablosuna eklendi.';
            END
            ELSE
            BEGIN
                PRINT 'ProductID kolonu zaten var.';
            END
        `);

        console.log("Şema güncelleme tamamlandı.");
        process.exit(0);
    } catch (err) {
        console.error("Hata:", err);
        process.exit(1);
    }
}

updateSchema();
