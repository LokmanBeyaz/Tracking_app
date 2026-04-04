const admin = require('firebase-admin');
const path = require('path');
const logger = require('../utils/logger');
const userRepository = require('../repositories/userRepository');

/**
 * NotificationService
 * Firebase Cloud Messaging (FCM) üzerinden mobil push notification gönderir.
 * Her çağrıda DB'deki Notifications tablosuna kayıt açılmaz (bu SP içinde yapılır).
 * Bu servis sadece FCM push bildiriminden sorumludur.
 */
class NotificationService {
    constructor() {
        this._initialized = false;
        this._init();
    }

    /**
     * Firebase Admin SDK başlat (tek seferlik)
     */
    _init() {
        try {
            const serviceAccountPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH;
            if (!serviceAccountPath || !require('fs').existsSync(serviceAccountPath)) {
                logger.warn('⚠️ NotificationService: FIREBASE_SERVICE_ACCOUNT_PATH bulunamadı. FCM kapalı.');
                return;
            }
            const serviceAccount = require(path.resolve(serviceAccountPath));
            admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
            this._initialized = true;
            logger.info('🔥 Firebase Admin SDK başlatıldı.');
        } catch (err) {
            logger.error('Firebase Admin başlatılamadı', { error: err.message });
        }
    }

    /**
     * Fiyat düşüşü bildirimi gönder
     * @param {number} productId
     * @param {string} productName
     * @param {number} oldPrice
     * @param {number} newPrice
     * @param {number} targetPrice
     */
    async sendPriceDropNotification(productId, productName, oldPrice, newPrice, targetPrice) {
        if (!this._initialized) return;

        try {
            // Bu ürünü takip eden ve FCM token'ı olan kullanıcıları getir
            const trackers = await userRepository.getTrackersWithTokens(productId);
            if (!trackers.length) return;

            // Sadece hedef fiyata ulaşanlara bildirim gönder
            const eligibleTokens = trackers
                .filter(t => newPrice <= targetPrice && t.FcmToken)
                .map(t => t.FcmToken);

            if (!eligibleTokens.length) return;

            // Toplu FCM bildirimi (max 500 token per batch)
            const batches = this._chunkArray(eligibleTokens, 500);
            for (const batch of batches) {
                const message = {
                    notification: {
                        title: 'Fiyat Düştü! 🎉',
                        body: `${productName.substring(0, 50)} fiyatı ${newPrice.toFixed(2)} TL'ye düştü!`,
                    },
                    data: {
                        productId: String(productId),
                        newPrice: String(newPrice),
                        oldPrice: String(oldPrice),
                        type: 'PRICE_DROP',
                    },
                    android: {
                        priority: 'high',
                        notification: { channelId: 'price_drop_channel', sound: 'default' },
                    },
                    apns: {
                        payload: { aps: { sound: 'default', badge: 1 } },
                    },
                    tokens: batch,
                };

                const response = await admin.messaging().sendEachForMulticast(message);
                logger.info(`FCM gönderildi: ${response.successCount} başarılı, ${response.failureCount} başarısız`, {
                    productId,
                    successCount: response.successCount,
                    failureCount: response.failureCount,
                });
            }
        } catch (err) {
            logger.error('NotificationService.sendPriceDropNotification failed', { productId, error: err.message });
        }
    }

    /**
     * Stok geri dönüşü bildirimi gönder
     * @param {number} productId
     * @param {string} productName
     */
    async sendBackInStockNotification(productId, productName) {
        if (!this._initialized) return;

        try {
            const trackers = await userRepository.getTrackersWithTokens(productId);
            if (!trackers.length) return;

            const tokens = trackers.map(t => t.FcmToken).filter(Boolean);
            if (!tokens.length) return;

            const batches = this._chunkArray(tokens, 500);
            for (const batch of batches) {
                const message = {
                    notification: {
                        title: 'Ürün Tekrar Stokta! 📦',
                        body: `${productName.substring(0, 60)} tekrar satışta!`,
                    },
                    data: {
                        productId: String(productId),
                        type: 'BACK_IN_STOCK',
                    },
                    tokens: batch,
                };
                await admin.messaging().sendEachForMulticast(message);
                logger.info('Stok bildirimi gönderildi', { productId });
            }
        } catch (err) {
            logger.error('NotificationService.sendBackInStockNotification failed', { productId, error: err.message });
        }
    }

    /**
     * Diziyi belirtilen boyutta parçalara böl
     * @param {Array} arr
     * @param {number} size
     * @returns {Array<Array>}
     */
    _chunkArray(arr, size) {
        const chunks = [];
        for (let i = 0; i < arr.length; i += size) {
            chunks.push(arr.slice(i, i + size));
        }
        return chunks;
    }
}

module.exports = new NotificationService();
