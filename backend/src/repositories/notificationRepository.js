const { sql, connectDB } = require('../config/db');
const logger = require('../utils/logger');

/**
 * NotificationRepository
 * Handles all SQL persistence for user price-drop and stock notifications.
 */
class NotificationRepository {
    async findByUserId(userId) {
        try {
            const pool = await connectDB();
            const result = await pool.request()
                .input('UserID', sql.Int, userId)
                .query(`
                    SELECT
                        n.*,
                        n.ProductID AS productId,
                        p.ProductURL,
                        p.ProductName,
                        p.ImageURL,
                        p.CurrentPrice,
                        p.ImageURLs,
                        ut.TargetPrice
                    FROM Notifications n
                    LEFT JOIN Products p ON n.ProductID = p.ProductID
                    LEFT JOIN UserTrackedItems ut ON p.ProductID = ut.ProductID AND n.UserID = ut.UserID
                    WHERE n.UserID = @UserID
                    ORDER BY n.CreatedAt DESC
                `);
            return result.recordset;
        } catch (err) {
            logger.error('NotificationRepository.findByUserId failed', { userId, error: err.message });
            throw err;
        }
    }

    async markAllAsRead(userId) {
        try {
            const pool = await connectDB();
            await pool.request()
                .input('UserID', sql.Int, userId)
                .query('UPDATE Notifications SET IsRead = 1 WHERE UserID = @UserID AND IsRead = 0');
        } catch (err) {
            logger.error('NotificationRepository.markAllAsRead failed', { userId, error: err.message });
            throw err;
        }
    }

    async deleteByIdForUser(notificationId, userId) {
        try {
            const pool = await connectDB();
            const result = await pool.request()
                .input('NotificationID', sql.Int, notificationId)
                .input('UserID', sql.Int, userId)
                .query('DELETE FROM Notifications WHERE NotificationID = @NotificationID AND UserID = @UserID');
            return result.rowsAffected[0] > 0;
        } catch (err) {
            logger.error('NotificationRepository.deleteByIdForUser failed', {
                notificationId,
                userId,
                error: err.message,
            });
            throw err;
        }
    }
}

module.exports = new NotificationRepository();
