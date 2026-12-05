const { sql, connectDB } = require('../config/db');
const logger = require('../utils/logger');

/**
 * UserRepository
 * Handles all SQL persistence for users, password reset tokens, and FCM tokens.
 */
class UserRepository {
    async findByEmail(email) {
        const pool = await connectDB();
        const result = await pool.request()
            .input('Email', sql.NVarChar, email)
            .query('SELECT * FROM Users WHERE Email = @Email');
        return result.recordset[0] || null;
    }

    async findById(userId) {
        const pool = await connectDB();
        const result = await pool.request()
            .input('UserID', sql.Int, userId)
            .query('SELECT UserID, FullName, Email, LastProfileUpdate FROM Users WHERE UserID = @UserID');
        return result.recordset[0] || null;
    }

    async create({ fullName, email, passwordHash }) {
        const pool = await connectDB();
        await pool.request()
            .input('FullName', sql.NVarChar, fullName)
            .input('Email', sql.NVarChar, email)
            .input('PasswordHash', sql.NVarChar, passwordHash)
            .query('INSERT INTO Users (FullName, Email, PasswordHash) VALUES (@FullName, @Email, @PasswordHash)');
    }

    async countResetRequestsSince(userId, sinceDate) {
        const pool = await connectDB();
        const result = await pool.request()
            .input('UserID', sql.Int, userId)
            .input('SinceDate', sql.DateTime, sinceDate)
            .query('SELECT COUNT(*) AS RequestCount FROM PasswordResetTokens WHERE UserID = @UserID AND CreatedAt >= @SinceDate');
        return result.recordset[0]?.RequestCount || 0;
    }

    async createResetToken({ userId, token, expirationDate }) {
        const pool = await connectDB();
        await pool.request()
            .input('UserID', sql.Int, userId)
            .input('Token', sql.NVarChar, token)
            .input('ExpirationDate', sql.DateTime, expirationDate)
            .query(`
                INSERT INTO PasswordResetTokens (UserID, Token, ExpirationDate, IsUsed)
                VALUES (@UserID, @Token, @ExpirationDate, 0)
            `);
    }

    async findValidResetToken(token) {
        const pool = await connectDB();
        const result = await pool.request()
            .input('Token', sql.NVarChar, token)
            .query('SELECT * FROM PasswordResetTokens WHERE Token = @Token AND IsUsed = 0 AND ExpirationDate > GETDATE()');
        return result.recordset[0] || null;
    }

    async resetPasswordWithToken({ userId, tokenId, passwordHash }) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);
        await transaction.begin();

        try {
            await transaction.request()
                .input('UserID', sql.Int, userId)
                .input('PasswordHash', sql.NVarChar, passwordHash)
                .query('UPDATE Users SET PasswordHash = @PasswordHash WHERE UserID = @UserID');

            await transaction.request()
                .input('TokenID', sql.Int, tokenId)
                .query('UPDATE PasswordResetTokens SET IsUsed = 1 WHERE TokenID = @TokenID');

            await transaction.commit();
        } catch (err) {
            await transaction.rollback();
            throw err;
        }
    }

    async updateProfile({ userId, fullName, passwordHash, updatedAt }) {
        const pool = await connectDB();
        const updateColumns = [];
        let request = pool.request()
            .input('UserID', sql.Int, userId)
            .input('Now', sql.DateTime, updatedAt);

        if (fullName) {
            updateColumns.push('FullName = @FullName');
            request = request.input('FullName', sql.NVarChar, fullName);
        }

        if (passwordHash) {
            updateColumns.push('PasswordHash = @PasswordHash');
            request = request.input('PasswordHash', sql.NVarChar, passwordHash);
        }

        if (updateColumns.length === 0) {
            return false;
        }

        updateColumns.push('LastProfileUpdate = @Now');
        await request.query(`UPDATE Users SET ${updateColumns.join(', ')} WHERE UserID = @UserID`);
        return true;
    }

    async saveFcmToken(userId, fcmToken) {
        try {
            const pool = await connectDB();
            await pool.request()
                .input('UserID', sql.Int, userId)
                .input('FcmToken', sql.NVarChar, fcmToken)
                .query('UPDATE Users SET FcmToken = @FcmToken WHERE UserID = @UserID');
            logger.info('FCM token saved', { userId });
        } catch (err) {
            logger.error('UserRepository.saveFcmToken failed', { userId, error: err.message });
            throw err;
        }
    }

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
