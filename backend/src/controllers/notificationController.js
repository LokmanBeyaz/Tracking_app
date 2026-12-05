const notificationRepository = require('../repositories/notificationRepository');
const logger = require('../utils/logger');

exports.getNotifications = async (req, res) => {
    const userId = req.user.id;

    try {
        const notifications = await notificationRepository.findByUserId(userId);
        return res.status(200).json(notifications);
    } catch (err) {
        logger.error('notificationController.getNotifications failed', { userId, error: err.message });
        return res.status(500).json({ message: 'Bildirimler alınırken hata oluştu.' });
    }
};

exports.markAllAsRead = async (req, res) => {
    const userId = req.user.id;

    try {
        await notificationRepository.markAllAsRead(userId);
        return res.status(200).json({ message: 'Tüm bildirimler okundu olarak işaretlendi.' });
    } catch (err) {
        logger.error('notificationController.markAllAsRead failed', { userId, error: err.message });
        return res.status(500).json({ message: 'Bildirimler güncellenirken hata oluştu.' });
    }
};

exports.deleteNotification = async (req, res) => {
    const userId = req.user.id;
    const notificationId = Number.parseInt(req.params.id, 10);

    if (!Number.isInteger(notificationId) || notificationId <= 0) {
        return res.status(400).json({ message: 'Geçersiz bildirim kimliği.' });
    }

    try {
        const deleted = await notificationRepository.deleteByIdForUser(notificationId, userId);
        if (!deleted) {
            return res.status(404).json({ message: 'Bildirim bulunamadı veya silme yetkiniz yok.' });
        }

        return res.status(200).json({ message: 'Bildirim silindi.' });
    } catch (err) {
        logger.error('notificationController.deleteNotification failed', {
            userId,
            notificationId,
            error: err.message,
        });
        return res.status(500).json({ message: 'Bildirim silinirken hata oluştu.' });
    }
};
