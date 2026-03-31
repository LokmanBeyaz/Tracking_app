const { sql } = require('../config/db');

// GET /api/notifications
exports.getNotifications = async (req, res) => {
    const userId = req.user.id;

    try {
        const pool = await sql.connect();

        // 1. İlgili kullanıcının bildirimlerini getir
        // Product tablosundan bazı temel bilgileri (ProductURL, CurrentPrice vs.) alabiliriz ancak
        // mobil uygulamada ProductModel oluşturacağımız için gerekli minimum bilgileri dönelim.
        const result = await pool.request()
            .input('UserID', sql.Int, userId)
            .query(`
                SELECT 
                    n.*, 
                    n.ProductID as productId,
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

        // Products tablosunda TargetPrice yok, o UserTrackedItems'da ancak bu
        // senaryoda mobil uygulamaya dummy atmıştık. DB'den gelenleri dönelim.
        // Bildirimleri olduğu gibi gönderiyoruz.
        res.status(200).json(result.recordset);

    } catch (err) {
        require('fs').appendFileSync('api_error.log', new Date().toISOString() + ' - ' + err.message + '\n' + err.stack + '\n\n');
        console.error(err);
        res.status(500).json({ message: 'Bildirimler alınırken hata oluştu.', error: err.message });
    }
};

// PUT /api/notifications/read-all
exports.markAllAsRead = async (req, res) => {
    const userId = req.user.id;

    try {
        const pool = await sql.connect();

        await pool.request()
            .input('UserID', sql.Int, userId)
            .query('UPDATE Notifications SET IsRead = 1 WHERE UserID = @UserID AND IsRead = 0');

        res.status(200).json({ message: 'Tüm bildirimler okundu olarak işaretlendi.' });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Bildirimler güncellenirken hata oluştu.' });
    }
};

// DELETE /api/notifications/:id
exports.deleteNotification = async (req, res) => {
    const userId = req.user.id;
    const notificationId = req.params.id;

    try {
        const pool = await sql.connect();

        // Sadece kullanıcıya ait olanı silmeye özen gösterelim
        const result = await pool.request()
            .input('NotificationID', sql.Int, notificationId)
            .input('UserID', sql.Int, userId)
            .query('DELETE FROM Notifications WHERE NotificationID = @NotificationID AND UserID = @UserID');

        if (result.rowsAffected[0] === 0) {
            return res.status(404).json({ message: 'Bildirim bulunamadı veya silme yetkiniz yok.' });
        }

        res.status(200).json({ message: 'Bildirim silindi.' });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Bildirim silinirken hata oluştu.' });
    }
};
