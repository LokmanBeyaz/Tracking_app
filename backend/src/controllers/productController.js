// const { sql } = require('../config/db');
// const { scrapeProduct } = require('../services/scraperService');

// // --- 1. YENİ TAKİP BAŞLAT ---
// exports.trackProduct = async (req, res) => {
//     const { productUrl, targetPrice } = req.body;
//     const userId = req.user ? req.user.id : null;

//     if (!userId) {
//         return res.status(401).json({ message: 'Kullanıcı kimliği doğrulanamadı.' });
//     }

//     try {
//         const pool = await sql.connect();

//         // A. Ürün genel tabloda (Products) var mı?
//         let productCheck = await pool.request()
//             .input('Url', sql.NVarChar, productUrl)
//             .query('SELECT ProductID FROM Products WHERE ProductURL = @Url');

//         let productId;

//         if (productCheck.recordset.length > 0) {
//             productId = productCheck.recordset[0].ProductID;
//         } else {
//             console.log("🕵️ Ürün ilk kez taranıyor...");
//             const scrapedData = await scrapeProduct(productUrl);

//             // Hata Kontrolü: Fiyat 0 veya veri çekilemediyse işlemi durdur
//             if (!scrapedData || scrapedData.price === 0) {
//                 console.error("❌ Fiyat çekilemedi. URL:", productUrl);
//                 return res.status(400).json({
//                     message: 'Ürün fiyatı tespit edilemedi. Lütfen linkin doğru olduğundan emin olun veya birkaç dakika sonra tekrar deneyin.'
//                 });
//             }

//             if (scrapedData.title === "Hata" || !scrapedData.title) {
//                 return res.status(400).json({ message: 'Ürün başlığı okunamadı.' });
//             }

//             // Ürünü genel havuza (Products) kaydet
//             const insertProduct = await pool.request()
//                 .input('URL', sql.NVarChar, productUrl)
//                 .input('Name', sql.NVarChar, scrapedData.title)
//                 .input('Image', sql.NVarChar, scrapedData.image || '')
//                 .input('Price', sql.Decimal(18, 2), scrapedData.price)
//                 .query(`
//                     INSERT INTO Products (ProductURL, ProductName, ImageURL, CurrentPrice) 
//                     OUTPUT INSERTED.ProductID 
//                     VALUES (@URL, @Name, @Image, @Price)
//                 `);

//             productId = insertProduct.recordset[0].ProductID;
//         }

//         // B. Kullanıcı bu ürünü zaten takip ediyor mu?
//         const trackCheck = await pool.request()
//             .input('UserID', sql.Int, userId)
//             .input('ProductID', sql.Int, productId)
//             .query('SELECT TrackID FROM UserTrackedItems WHERE UserID = @UserID AND ProductID = @ProductID');

//         if (trackCheck.recordset.length > 0) {
//             return res.status(400).json({ message: 'Bu ürünü zaten takip ediyorsunuz.' });
//         }

//         // C. Kullanıcının takip listesine (UserTrackedItems) ekle
//         await pool.request()
//             .input('UserID', sql.Int, userId)
//             .input('ProductID', sql.Int, productId)
//             .input('TargetPrice', sql.Decimal(18, 2), targetPrice)
//             .query(`
//                 INSERT INTO UserTrackedItems (UserID, ProductID, TargetPrice) 
//                 VALUES (@UserID, @ProductID, @TargetPrice)
//             `);

//         res.status(201).json({ message: 'Takip başarıyla başlatıldı!', productId: productId });

//     } catch (err) {
//         console.error("Controller Hatası:", err);
//         res.status(500).json({ message: 'Bir hata oluştu.', error: err.message });
//     }
// };

// // --- 2. LİSTEMİ GETİR ---
// exports.getMyList = async (req, res) => {
//     const userId = req.user.id;

//     try {
//         const pool = await sql.connect();
//         const result = await pool.request()
//             .input('UserID', sql.Int, userId)
//             .query(`
//                 SELECT 
//                     T.TrackID, T.TargetPrice, T.Status, 
//                     P.ProductName, P.CurrentPrice, P.ImageURL, P.ProductURL
//                 FROM UserTrackedItems T
//                 JOIN Products P ON T.ProductID = P.ProductID
//                 WHERE T.UserID = @UserID
//             `);

//         res.json(result.recordset);
//     } catch (err) {
//         console.error("Liste getirme hatası:", err);
//         res.status(500).json({ message: 'Liste getirilemedi.' });
//     }
// };

// // --- 3. HEDEF FİYATI GÜNCELLE ---
// exports.updateTargetPrice = async (req, res) => {
//     const { id } = req.params; // TrackID
//     const { targetPrice } = req.body;
//     const userId = req.user.id;

//     try {
//         const pool = await sql.connect();

//         const result = await pool.request()
//             .input('TrackID', sql.Int, id)
//             .input('UserID', sql.Int, userId)
//             .input('TargetPrice', sql.Decimal(18, 2), targetPrice)
//             .query('UPDATE UserTrackedItems SET TargetPrice = @TargetPrice WHERE TrackID = @TrackID AND UserID = @UserID');

//         if (result.rowsAffected[0] === 0) {
//             return res.status(404).json({ message: 'Ürün bulunamadı veya yetkiniz yok.' });
//         }

//         res.json({ message: 'Hedef fiyat başarıyla güncellendi.' });
//     } catch (err) {
//         console.error("Hedef güncelleme hatası:", err);
//         res.status(500).json({ message: 'Sunucu hatası.' });
//     }
// };

// // --- 4. TAKİBİ DURDUR (SİL) ---
// exports.deleteProduct = async (req, res) => {
//     const { id } = req.params; // TrackID
//     const userId = req.user.id;

//     try {
//         const pool = await sql.connect();   

//         const result = await pool.request()
//             .input('TrackID', sql.Int, id)
//             .input('UserID', sql.Int, userId)
//             .query('DELETE FROM UserTrackedItems WHERE TrackID = @TrackID AND UserID = @UserID');

//         if (result.rowsAffected[0] === 0) {
//             return res.status(404).json({ message: 'Ürün bulunamadı veya yetkiniz yok.' });
//         }

//         res.json({ message: 'Ürün takibi başarıyla durduruldu.' });
//     } catch (err) {
//         console.error("Ürün silme hatası:", err);
//         res.status(500).json({ message: 'Sunucu hatası.' });
//     }
// };



const { sql } = require('../config/db');
const scraperService = require('../services/scraperService');

class ProductController {
    async trackProduct(req, res) {
        const { productUrl, targetPrice } = req.body;
        const userId = req.user?.id;

        if (!userId) return res.status(401).json({ message: 'Yetkisiz erişim.' });

        try {
            const pool = await sql.connect();

            // Her seferinde fresh scrape yap — fiyat/görsel/başlık güncel olsun
            console.log('🕵️ URL scrape ediliyor...');
            
            let scrapedData;
            try {
                scrapedData = await scraperService.scrapeProduct(productUrl);
            } catch (scrError) {
                if (scrError.message === 'SITE_NOT_SUPPORTED') {
                    return res.status(400).json({
                        message: 'product.site_not_supported',
                    });
                }
                throw scrError;
            }

            if (!scrapedData || scrapedData.price === 0) {
                return res.status(400).json({
                    message: 'product.price_not_found',
                });
            }

            const productName = scrapedData.title && scrapedData.title !== 'İsimsiz Ürün' 
                ? scrapedData.title 
                : (productUrl.split('/').pop() || 'Yeni Ürün');

            const imageUrlsJson = JSON.stringify(scrapedData.images || []);

            // 1. Ürün DB'de var mı?
            let productCheck = await pool.request()
                .input('Url', sql.NVarChar, productUrl)
                .query('SELECT ProductID FROM Products WHERE ProductURL = @Url');

            let productId;

            if (productCheck.recordset.length > 0) {
                // Mevcut kaydı güncel verilerle güncelle (SP üzerinden: Update + History + Notification)
                productId = productCheck.recordset[0].ProductID;
                
                await pool.request()
                    .input('ProductID', sql.Int, productId)
                    .input('NewPrice', sql.Decimal(18, 2), scrapedData.price)
                    .input('NewName', sql.NVarChar, scrapedData.title || 'İsimsiz Ürün')
                    .input('NewImage', sql.NVarChar, scrapedData.image || '')
                    .input('NewSeller', sql.NVarChar, scrapedData.seller || 'Bilinmeyen Satıcı')
                    .execute('sp_UpdateProductPrice');

                console.log('✅ Mevcut ürün güncellendi (SP via API), ProductID:', productId);
            } else {
                // Yeni ürün ekle
                const insertProduct = await pool.request()
                    .input('URL', sql.NVarChar, productUrl)
                    .input('Name', sql.NVarChar, scrapedData.title || 'İsimsiz Ürün')
                    .input('Seller', sql.NVarChar, scrapedData.seller || 'Bilinmeyen Satıcı')
                    .input('Image', sql.NVarChar, scrapedData.image || '')
                    .input('ImageURLs', sql.NVarChar(sql.MAX), imageUrlsJson)
                    .input('Price', sql.Decimal(18, 2), scrapedData.price)
                    .query(`
                        INSERT INTO Products (ProductURL, ProductName, SellerName, ImageURL, ImageURLs, CurrentPrice) 
                        OUTPUT INSERTED.ProductID 
                        VALUES (@URL, @Name, @Seller, @Image, @ImageURLs, @Price)
                    `);
                productId = insertProduct.recordset[0].ProductID;
                
                // İLK FİYAT GEÇMİŞİ KAYDI (SP üzerinden başlatıyoruz ki tüm audit logic çalışsın)
                await pool.request()
                    .input('ProductID', sql.Int, productId)
                    .input('NewPrice', sql.Decimal(18, 2), scrapedData.price)
                    .input('NewName', sql.NVarChar, scrapedData.title || 'İsimsiz Ürün')
                    .input('NewImage', sql.NVarChar, scrapedData.image || '')
                    .input('NewSeller', sql.NVarChar, scrapedData.seller || 'Bilinmeyen Satıcı')
                    .execute('sp_UpdateProductPrice');

                console.log('✅ Yeni ürün eklendi ve ilk fiyat kaydı işlendi, ProductID:', productId);
            }

            // 2. Kullanıcı zaten takip ediyor mu?
            const trackCheck = await pool.request()
                .input('UID', sql.Int, userId)
                .input('PID', sql.Int, productId)
                .query('SELECT TrackID FROM UserTrackedItems WHERE UserID = @UID AND ProductID = @PID');

            if (trackCheck.recordset.length > 0) {
                return res.status(400).json({ message: 'Bu ürünü zaten takip ediyorsunuz.' });
            }

            await pool.request()
                .input('UID', sql.Int, userId)
                .input('PID', sql.Int, productId)
                .input('TP', sql.Decimal(18, 2), targetPrice)
                .query('INSERT INTO UserTrackedItems (UserID, ProductID, TargetPrice) VALUES (@UID, @PID, @TP)');

            res.status(201).json({
                message: 'Takip başlatıldı!',
                product: {
                    id: productId,
                    title: scrapedData.title,
                    price: scrapedData.price,
                    image: scrapedData.image,
                    images: scrapedData.images,
                },
            });

        } catch (err) {
            console.error('Controller Hatası:', err);
            res.status(500).json({ message: 'Sunucu hatası.' });
        }
    }

    // ── Anlık scrape — sadece veri çek, kaydetme ──
    async scrapeOnly(req, res) {
        const { url } = req.body;
        if (!url) return res.status(400).json({ message: 'URL gerekli.' });
        try {
            const data = await scraperService.scrapeProduct(url, 2);
            res.json(data);
        } catch (e) {
            res.status(500).json({ message: 'Scrape hatası.', error: e.message });
        }
    }

    async getMyList(req, res) {
        try {
            const pool = await sql.connect();
            const result = await pool.request()
                .input('UID', sql.Int, req.user.id)
                .query(`
                    SELECT T.TrackID, T.TargetPrice, P.ProductID as productId, P.ProductName, P.SellerName, P.CurrentPrice, P.ImageURL, P.ImageURLs, P.ProductURL, P.LastUpdated
                    FROM UserTrackedItems T
                    JOIN Products P ON T.ProductID = P.ProductID
                    WHERE T.UserID = @UID
                `);
            res.json(result.recordset);
        } catch (e) { res.status(500).json({ message: 'Liste alınamadı.' }); }
    }

    async updateTargetPrice(req, res) {
        const { id } = req.params; // TrackID
        const { targetPrice } = req.body;
        const userId = req.user.id;

        try {
            const pool = await sql.connect();
            const result = await pool.request()
                .input('TrackID', sql.Int, id)
                .input('UserID', sql.Int, userId)
                .input('TargetPrice', sql.Decimal(18, 2), targetPrice)
                .query('UPDATE UserTrackedItems SET TargetPrice = @TargetPrice WHERE TrackID = @TrackID AND UserID = @UserID');

            if (result.rowsAffected[0] === 0) {
                return res.status(404).json({ message: 'Ürün bulunamadı veya yetkiniz yok.' });
            }

            res.json({ message: 'Hedef fiyat başarıyla güncellendi.' });
        } catch (err) {
            console.error('Hedef güncelleme hatası:', err);
            res.status(500).json({ message: 'Sunucu hatası.' });
        }
    }

    async deleteProduct(req, res) {
        const { id } = req.params; // TrackID
        const userId = req.user.id;

        try {
            const pool = await sql.connect();
            const result = await pool.request()
                .input('TrackID', sql.Int, id)
                .input('UserID', sql.Int, userId)
                .query('DELETE FROM UserTrackedItems WHERE TrackID = @TrackID AND UserID = @UserID');

            if (result.rowsAffected[0] === 0) {
                return res.status(404).json({ message: 'Ürün bulunamadı veya yetkiniz yok.' });
            }

            res.json({ message: 'Ürün takibi başarıyla durduruldu.' });
        } catch (err) {
            console.error('Ürün silme hatası:', err);
            res.status(500).json({ message: 'Sunucu hatası.' });
        }
    }

    async getProductDetail(req, res) {
        const { id } = req.params; // ProductID
        const userId = req.user.id;

        try {
            const pool = await sql.connect();
            const result = await pool.request()
                .input('PID', sql.Int, id)
                .input('UID', sql.Int, userId)
                .query(`
                    SELECT 
                        p.*, 
                        ut.TargetPrice, 
                        ut.TrackID as trackId,
                        ut.IsNotificationEnabled,
                        ut.Status
                    FROM Products p
                    JOIN UserTrackedItems ut ON p.ProductID = ut.ProductID
                    WHERE p.ProductID = @PID AND ut.UserID = @UID
                `);

            if (result.recordset.length === 0) {
                return res.status(404).json({ message: 'Ürün bulunamadı.' });
            }

            res.json(result.recordset[0]);
        } catch (err) {
            console.error('Ürün detay getirme hatası:', err);
            res.status(500).json({ message: 'Detay verileri alınamadı.' });
        }
    }

    async getProductHistory(req, res) {
        const { id } = req.params; // ProductID
        try {
            const pool = await sql.connect();
            const result = await pool.request()
                .input('PID', sql.Int, id)
                .query(`
                    SELECT Price, RecordDate 
                    FROM PriceHistory 
                    WHERE ProductID = @PID 
                    ORDER BY RecordDate DESC
                `);
            res.json(result.recordset);
        } catch (e) {
            console.error('Geçmiş getirme hatası:', e);
            res.status(500).json({ message: 'Geçmiş verileri alınamadı.' });
        }
    }
}

module.exports = new ProductController();