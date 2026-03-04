const cron = require('node-cron');
const { sql } = require('../config/db');
const scraperService = require('../services/scraperService');

// Fiyat Kontrol Fonksiyonu (Artık dışarıdan erişilebilir)
const checkPrices = async () => {
    console.log('⏰ Fiyat kontrol döngüsü başladı...');

    try {
        const pool = await sql.connect();

        // Takip edilen ürünleri getir
        const products = await pool.request()
            .query('SELECT DISTINCT ProductID, ProductURL, CurrentPrice, ProductName FROM Products');

        if (products.recordset.length === 0) {
            console.log("⚠️ Veritabanında takip edilen hiç ürün yok!");
            return;
        }

        for (const product of products.recordset) {
            // Her ürün için 2 saniye bekle
            await new Promise(resolve => setTimeout(resolve, 2000));

            console.log(`🔍 Taranıyor: ${product.ProductName ? product.ProductName.substring(0, 20) : 'İsimsiz'}...`);

            // Güncel veriyi çek
            const newData = await scraperService.scrapeProduct(product.ProductURL);

            if (!newData || newData.price === 0) {
                console.log(`❌ Fiyat çekilemedi: ${product.ProductURL}`);
                continue;
            }

            // Fiyat kontrolü
            if (newData.price != product.CurrentPrice) {
                console.log(`💰 Fiyat Değişti! Eski: ${product.CurrentPrice} -> Yeni: ${newData.price}`);

                // Fiyatı güncelle
                await pool.request()
                    .input('Price', sql.Decimal(18, 2), newData.price)
                    .input('PID', sql.Int, product.ProductID)
                    .query('UPDATE Products SET CurrentPrice = @Price, LastUpdated = GETDATE() WHERE ProductID = @PID');

                // Geçmişe ekle
                await pool.request()
                    .input('PID', sql.Int, product.ProductID)
                    .input('Price', sql.Decimal(18, 2), newData.price)
                    .query('INSERT INTO PriceHistory (ProductID, Price) VALUES (@PID, @Price)');

                // Bildirim Kontrolü
                const usersToNotify = await pool.request()
                    .input('PID', sql.Int, product.ProductID)
                    .input('CurrentPrice', sql.Decimal(18, 2), newData.price)
                    .query(`
                        SELECT UserID, TargetPrice 
                        FROM UserTrackedItems 
                        WHERE ProductID = @PID 
                        AND TargetPrice >= @CurrentPrice
                        AND IsNotificationEnabled = 1
                    `);

                if (usersToNotify.recordset.length > 0) {
                    for (const user of usersToNotify.recordset) {
                        const message = `${product.ProductName} ürününüzün fiyatı düştü ${newData.price} TL (Hedef fiyat: ${user.TargetPrice} TL)`;

                        await pool.request()
                            .input('UID', sql.Int, user.UserID)
                            .input('Title', sql.NVarChar, 'Fiyat Düştü! 🎉')
                            .input('Message', sql.NVarChar, message)
                            .input('Type', sql.NVarChar, 'PriceDrop')
                            .query('INSERT INTO Notifications (UserID, Title, Message, Type) VALUES (@UID, @Title, @Message, @Type)');

                        console.log(`🔔 Kullanıcı ${user.UserID} için bildirim oluşturuldu.`);
                    }
                } else {
                    console.log("ℹ️ Fiyat değişti ama kimsenin hedef fiyatına inmedi.");
                }

            } else {
                console.log(`💤 Değişiklik yok. (DB: ${product.CurrentPrice} - Site: ${newData.price})`);
            }
        }
        console.log('✅ Fiyat kontrol döngüsü tamamlandı.');

    } catch (err) {
        console.error('❌ Cron Job Hatası:', err);
    }
};

const startCronJob = () => {
    // Günde 4 kez çalış (09:00, 13:00, 18:00, 21:00)
    cron.schedule('0 9,13,18,21 * * *', () => {
        checkPrices();
    });
    console.log('⏳ Otomatik fiyat takip servisi başlatıldı (Günde 4 kez: 09:00, 13:00, 18:00, 21:00).');
};

// checkPrices fonksiyonunu da dışarı aktarıyoruz ki server.js'den manuel çağırabilelim
module.exports = { startCronJob, checkPrices };