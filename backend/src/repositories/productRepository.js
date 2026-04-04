const { sql, connectDB } = require('../config/db');
const logger = require('../utils/logger');

/**
 * ProductRepository
 * Tüm Products ve UserTrackedItems sorguları bu katmanda toplanır.
 * Controller'lar doğrudan DB'ye erişmez.
 */
class ProductRepository {

    /**
     * URL'ye göre ürün ara
     * @param {string} url
     * @returns {Promise<Object|null>}
     */
    async findByUrl(url) {
        try {
            const pool = await connectDB();
            const result = await pool.request()
                .input('Url', sql.NVarChar, url)
                .query('SELECT * FROM Products WHERE ProductURL = @Url');
            return result.recordset[0] || null;
        } catch (err) {
            logger.error('ProductRepository.findByUrl failed', { url, error: err.message });
            throw err;
        }
    }

    /**
     * Yeni ürün oluştur
     * @param {Object} data - { url, name, image, price, images, siteName }
     * @returns {Promise<number>} - Yeni ürünün ProductID'si
     */
    async create({ url, name, image, price, images, siteName }) {
        try {
            const pool = await connectDB();
            const result = await pool.request()
                .input('URL', sql.NVarChar, url)
                .input('Name', sql.NVarChar, name || 'İsimsiz Ürün')
                .input('Image', sql.NVarChar, image || '')
                .input('Price', sql.Decimal(18, 2), price)
                .input('ImageURLs', sql.NVarChar(sql.MAX), JSON.stringify(images || []))
                .input('SiteName', sql.NVarChar, siteName || '')
                .query(`
                    INSERT INTO Products (ProductURL, ProductName, ImageURL, CurrentPrice, ImageURLs, SiteName, StockStatus) 
                    OUTPUT INSERTED.ProductID 
                    VALUES (@URL, @Name, @Image, @Price, @ImageURLs, @SiteName, 'InStock')
                `);
            return result.recordset[0].ProductID;
        } catch (err) {
            logger.error('ProductRepository.create failed', { url, error: err.message });
            throw err;
        }
    }

    /**
     * Ürün fiyatını ve görsellerini güncelle (SP üzerinden)
     * @param {number} productId
     * @param {Object} data - { price, name, image, seller, stock, images }
     */
    async updatePrice(productId, { price, name, image, seller, stock, images }) {
        try {
            const pool = await connectDB();
            // SP ile fiyat/stok/bildirim mantığını çalıştır
            await pool.request()
                .input('ProductID', sql.Int, productId)
                .input('NewPrice', sql.Decimal(18, 2), price)
                .input('NewName', sql.NVarChar, name || null)
                .input('NewImage', sql.NVarChar, image || null)
                .input('NewSeller', sql.NVarChar, seller || null)
                .input('NewStock', sql.NVarChar, stock || 'InStock')
                .execute('sp_UpdateProductPrice');

            // Çoklu görsel listesini de ayrıca güncelle
            if (images && images.length > 0) {
                await pool.request()
                    .input('PID', sql.Int, productId)
                    .input('Imgs', sql.NVarChar(sql.MAX), JSON.stringify(images))
                    .query('UPDATE Products SET ImageURLs = @Imgs WHERE ProductID = @PID');
            }
        } catch (err) {
            logger.error('ProductRepository.updatePrice failed', { productId, error: err.message });
            throw err;
        }
    }

    /**
     * Kullanıcının bu ürünü takip edip etmediğini kontrol et
     * @param {number} userId
     * @param {number} productId
     * @returns {Promise<boolean>}
     */
    async isTrackedByUser(userId, productId) {
        try {
            const pool = await connectDB();
            const r = await pool.request()
                .input('UserID', sql.Int, userId)
                .input('ProductID', sql.Int, productId)
                .query('SELECT TrackID FROM UserTrackedItems WHERE UserID = @UserID AND ProductID = @ProductID');
            return r.recordset.length > 0;
        } catch (err) {
            logger.error('ProductRepository.isTrackedByUser failed', { userId, productId, error: err.message });
            throw err;
        }
    }

    /**
     * Kullanıcının takip listesine ürün ekle
     * @param {number} userId
     * @param {number} productId
     * @param {number} targetPrice
     * @returns {Promise<void>}
     */
    async addToTracking(userId, productId, targetPrice) {
        try {
            const pool = await connectDB();
            await pool.request()
                .input('UserID', sql.Int, userId)
                .input('ProductID', sql.Int, productId)
                .input('TargetPrice', sql.Decimal(18, 2), targetPrice)
                .query(`
                    INSERT INTO UserTrackedItems (UserID, ProductID, TargetPrice, IsNotificationEnabled) 
                    VALUES (@UserID, @ProductID, @TargetPrice, 1)
                `);
        } catch (err) {
            logger.error('ProductRepository.addToTracking failed', { userId, productId, error: err.message });
            throw err;
        }
    }

    /**
     * Kullanıcının takip listesini getir
     * @param {number} userId
     * @returns {Promise<Array>}
     */
    async getMyList(userId) {
        try {
            const pool = await connectDB();
            const result = await pool.request()
                .input('UserID', sql.Int, userId)
                .query(`
                    SELECT 
                        T.TrackID, T.TargetPrice, T.Status, T.IsNotificationEnabled, T.CreatedAt,
                        P.ProductID, P.ProductName, P.CurrentPrice, P.ImageURL, 
                        P.ImageURLs, P.ProductURL, P.SiteName, P.StockStatus, P.LastUpdated,
                        P.PriceLastChangedAt
                    FROM UserTrackedItems T
                    JOIN Products P ON T.ProductID = P.ProductID
                    WHERE T.UserID = @UserID
                    ORDER BY 
                        ISNULL(P.PriceLastChangedAt, '1900-01-01') DESC, 
                        T.CreatedAt DESC
                `);
            return result.recordset;
        } catch (err) {
            logger.error('ProductRepository.getMyList failed', { userId, error: err.message });
            throw err;
        }
    }

    /**
     * Tekil ürün detayını getir
     * @param {number} trackId
     * @param {number} userId
     * @returns {Promise<Object|null>}
     */
    async getDetail(trackId, userId) {
        try {
            const pool = await connectDB();
            const result = await pool.request()
                .input('TrackID', sql.Int, trackId)
                .input('UserID', sql.Int, userId)
                .query(`
                    SELECT 
                        T.TrackID, T.TargetPrice, T.Status,
                        P.ProductID, P.ProductName, P.CurrentPrice, P.ImageURL, 
                        P.ImageURLs, P.ProductURL, P.SiteName, P.StockStatus
                    FROM UserTrackedItems T
                    JOIN Products P ON T.ProductID = P.ProductID
                    WHERE T.TrackID = @TrackID AND T.UserID = @UserID
                `);
            return result.recordset[0] || null;
        } catch (err) {
            logger.error('ProductRepository.getDetail failed', { trackId, error: err.message });
            throw err;
        }
    }

    /**
     * Hedef fiyatı güncelle
     * @param {number} trackId
     * @param {number} userId
     * @param {number} newPrice
     * @returns {Promise<boolean>}
     */
    async updateTargetPrice(trackId, userId, newPrice) {
        try {
            const pool = await connectDB();
            const r = await pool.request()
                .input('TrackID', sql.Int, trackId)
                .input('UserID', sql.Int, userId)
                .input('TargetPrice', sql.Decimal(18, 2), newPrice)
                .query('UPDATE UserTrackedItems SET TargetPrice = @TargetPrice WHERE TrackID = @TrackID AND UserID = @UserID');
            return r.rowsAffected[0] > 0;
        } catch (err) {
            logger.error('ProductRepository.updateTargetPrice failed', { trackId, error: err.message });
            throw err;
        }
    }

    /**
     * Takibi durdur (sil)
     * Eğer ürünü başka hiç kimse takip etmiyorsa, Products tablosundan da tamamen temizle (Orphan Cleanup).
     * @param {number} trackId
     * @param {number} userId
     * @returns {Promise<boolean>}
     */
    async removeFromTracking(trackId, userId) {
        try {
            const pool = await connectDB();
            
            // 1. Önce ProductID'yi al
            const check = await pool.request()
                .input('TID', sql.Int, trackId)
                .query('SELECT ProductID FROM UserTrackedItems WHERE TrackID = @TID');
            
            if (check.recordset.length === 0) return false;
            const productId = check.recordset[0].ProductID;

            // 2. Takip kaydını sil
            const r = await pool.request()
                .input('TrackID', sql.Int, trackId)
                .input('UserID', sql.Int, userId)
                .query('DELETE FROM UserTrackedItems WHERE TrackID = @TrackID AND UserID = @UserID');
            
            const deleted = r.rowsAffected[0] > 0;

            if (deleted) {
                // 3. Başka takipçisi var mı kontrol et
                const trackers = await pool.request()
                    .input('PID', sql.Int, productId)
                    .query('SELECT COUNT(*) as count FROM UserTrackedItems WHERE ProductID = @PID');
                
                // 4. Eğer kimse takip etmiyorsa Products tablosundan da sil (PriceHistory cascade ile silinir)
                if (trackers.recordset[0].count === 0) {
                    await pool.request()
                        .input('PID', sql.Int, productId)
                        .query('DELETE FROM Products WHERE ProductID = @PID');
                    logger.info('Orphan ürün temizlendi', { productId });
                }
            }

            return deleted;
        } catch (err) {
            logger.error('ProductRepository.removeFromTracking failed', { trackId, error: err.message });
            throw err;
        }
    }

    /**
     * Fiyat geçmişini getir
     * @param {number} productId
     * @returns {Promise<Array>}
     */
    async getPriceHistory(productId) {
        try {
            const pool = await connectDB();
            const result = await pool.request()
                .input('ProductID', sql.Int, productId)
                .query(`
                    SELECT TOP 30 Price, RecordDate 
                    FROM PriceHistory 
                    WHERE ProductID = @ProductID 
                    ORDER BY RecordDate DESC
                `);
            return result.recordset;
        } catch (err) {
            logger.error('ProductRepository.getPriceHistory failed', { productId, error: err.message });
            throw err;
        }
    }

    /**
     * Fiyat takibi için tüm ürünleri getir (cron job için)
     * @returns {Promise<Array>}
     */
    async findAllForTracking() {
        try {
            const pool = await connectDB();
            const result = await pool.request()
                .query('SELECT DISTINCT ProductID, ProductURL, CurrentPrice, ProductName, StockStatus FROM Products');
            return result.recordset;
        } catch (err) {
            logger.error('ProductRepository.findAllForTracking failed', { error: err.message });
            throw err;
        }
    }
}

module.exports = new ProductRepository();
