const { sql, connectDB } = require('../config/db');
const logger = require('../utils/logger');

/**
 * UserRepository
 * Users tablosundaki FCM token ve takipçi sorguları.
 */
class UserRepository {

    /**
     * FCM token'ı kaydet / güncelle
     * @param {number} userId
     * @param {string} fcmToken
     */
    async saveFcmToken(userId, fcmToken) {
        try {
            const pool = await connectDB();
            await pool.request()
                .input('UserID', sql.Int, userId)
                .input('FcmToken', sql.NVarChar, fcmToken)
                .query('UPDATE Users SET FcmToken = @FcmToken WHERE UserID = @UserID');
            logger.info('FCM token kaydedildi', { userId });
        } catch (err) {
            logger.error('UserRepository.saveFcmToken failed', { userId, error: err.message });
            throw err;
        }
    }

    /**
     * Bir ürünü takip eden kullanıcıların FCM token'larını getir (bildirim göndermek için)
     * @param {number} productId
     * @returns {Promise<Array<{userId: number, fcmToken: string}>>}
     */
    async getTrackersWithTokens(productId) {
        try {
            const pool = await connectDB();
            const result = await pool.request()
                .input('ProductID', sql.Int, productId)
                .query(`
                    SELECT ut.UserID, u.FcmToken
                    FROM UserTrackedItems ut
                    JOIN Users u ON ut.UserID = u.UserID
                    WHERE ut.ProductID = @ProductID
                      AND ut.IsNotificationEnabled = 1
                      AND u.FcmToken IS NOT NULL
                `);
            return result.recordset;
        } catch (err) {
            logger.error('UserRepository.getTrackersWithTokens failed', { productId, error: err.message });
            throw err;
        }
    }
}

module.exports = new UserRepository();
