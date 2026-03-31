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

        // Ürünleri 3'lü gruplar halinde işle (Hız ve IP güvenliği dengesi)
        const CHUNK_SIZE = 3;
        for (let i = 0; i < products.recordset.length; i += CHUNK_SIZE) {
            const chunk = products.recordset.slice(i, i + CHUNK_SIZE);
            console.log(`📦 İşleniyor: Chunk ${Math.floor(i / CHUNK_SIZE) + 1}/${Math.ceil(products.recordset.length / CHUNK_SIZE)}`);

            // Chunk içindeki ürünleri paralel başlat
            await Promise.all(chunk.map(async (product) => {
                try {
                    // Her ürün başlangıcında hafif bir offset (0-1 sn) vererek aynı anda vurmayı engelle
                    await new Promise(resolve => setTimeout(resolve, Math.random() * 1000));

                    console.log(`🔍 Taranıyor: ${product.ProductName ? product.ProductName.substring(0, 20) : 'İsimsiz'}...`);

                    const newData = await scraperService.scrapeProduct(product.ProductURL);

                    if (!newData || newData.price === 0) {
                        console.log(`❌ Fiyat çekilemedi: ${product.ProductURL}`);
                        return;
                    }

                    // Fiyat Değişti mi?
                    const isPriceChanged = newData.price != product.CurrentPrice;

                    if (isPriceChanged) {
                        console.log(`💰 Fiyat Değişti! ${product.ProductName.substring(0, 20)}: ${product.CurrentPrice} -> ${newData.price}`);

                        // Fiyatı güncelle ve Geçmişe ekle
                        await pool.request()
                            .input('Price', sql.Decimal(18, 2), newData.price)
                            .input('PID', sql.Int, product.ProductID)
                            .query('UPDATE Products SET CurrentPrice = @Price, LastUpdated = GETDATE() WHERE ProductID = @PID');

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

                        for (const user of usersToNotify.recordset) {
                            const oldPrice = product.CurrentPrice;
                            const newPrice = newData.price;
                            const diff = oldPrice - newPrice;
                            const percent = Math.round((diff / oldPrice) * 100);

                            const message = `${product.ProductName} için büyük bir fırsat! 📉 %${percent} indirimle fiyat ${oldPrice} TL -> ${newPrice} TL'ye düştü!`;

                            await pool.request()
                                .input('UID', sql.Int, user.UserID)
                                .input('PID', sql.Int, product.ProductID)
                                .input('Title', sql.NVarChar, 'Muhteşem İndirim! 📉')
                                .input('Message', sql.NVarChar, message)
                                .input('Type', sql.NVarChar, 'PriceDrop')
                                .query('INSERT INTO Notifications (UserID, ProductID, Title, Message, Type) VALUES (@UID, @PID, @Title, @Message, @Type)');
                        }
                    } else {
                        // Fiyat değişmese bile LastUpdated tarihini güncelle (Verinin taze olduğunu bilmek için)
                        await pool.request()
                            .input('PID', sql.Int, product.ProductID)
                            .query('UPDATE Products SET LastUpdated = GETDATE() WHERE ProductID = @PID');
                        console.log(`💤 Değişiklik yok: ${product.ProductName.substring(0, 20)}`);
                    }
                } catch (err) {
                    console.error(`❌ Ürün tarama hatası (${product.ProductID}):`, err.message);
                }
            }));

            // Chunk'lar arası kısa bekleme (Bot tespiti koruması)
            if (i + CHUNK_SIZE < products.recordset.length) {
                await new Promise(resolve => setTimeout(resolve, 3000));
            }
        }
        console.log('✅ Fiyat kontrol döngüsü tamamlandı.');

    } catch (err) {
        console.error('❌ Cron Job Hatası:', err);
    }
};

const startCronJob = () => {
    // Dakikada 1 kez çalış
    cron.schedule('*/1 * * * *', () => {
        checkPrices();
    });
    console.log('⏳ Otomatik fiyat takip servisi başlatıldı (Dakikada 1 kez çalışıyor).');
};

// checkPrices fonksiyonunu da dışarı aktarıyoruz ki server.js'den manuel çağırabilelim
module.exports = { startCronJob, checkPrices };