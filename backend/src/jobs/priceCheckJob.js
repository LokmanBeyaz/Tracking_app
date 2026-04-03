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
                        console.log(`❌ Fiyat çekilemedi (Skip): [ID:${product.ProductID}] ${product.ProductURL}`);
                        return;
                    }

                    const oldPrice = Number(product.CurrentPrice || 0);
                    const newPrice = Number(newData.price);

                    // Master Scraper: Tüm mantık (Update, History, Notification) tek bir Stored Procedure ile hallediliyor.
                    await pool.request()
                        .input('ProductID', sql.Int, product.ProductID)
                        .input('NewPrice', sql.Decimal(18, 2), newPrice)
                        .input('NewName', sql.NVarChar, newData.title || product.ProductName)
                        .input('NewImage', sql.NVarChar, newData.image || '')
                        .input('NewSeller', sql.NVarChar, newData.seller || 'Bilinmeyen Satıcı')
                        .execute('sp_UpdateProductPrice');

                    if (Math.abs(oldPrice - newPrice) > 0.01) {
                        console.log(`💰 Fiyat Değişti! [ID:${product.ProductID}] ${product.ProductName.substring(0, 20)}: ${oldPrice} -> ${newPrice} (DB Prosedürü İşlendi)`);
                    } else {
                        console.log(`💤 Değişiklik yok: [ID:${product.ProductID}] ${product.ProductName.substring(0, 20)}`);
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
    // 5 dakikada 1 kez çalış
    cron.schedule('*/5 * * * *', () => {
        checkPrices();
    });
    console.log('⏳ Otomatik fiyat takip servisi başlatıldı (Her 5 dakikada bir çalışıyor).');
};

// checkPrices fonksiyonunu da dışarı aktarıyoruz ki server.js'den manuel çağırabilelim
module.exports = { startCronJob, checkPrices };