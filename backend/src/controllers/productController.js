const scraperService = require('../services/scraperService');
const productRepository = require('../repositories/productRepository');
const userRepository = require('../repositories/userRepository');
const logger = require('../utils/logger');

/**
 * ProductController (Refactored — Master Architecture)
 * Sadece HTTP istek/yanıt yönetimi burada.
 * Tüm iş mantığı ve SQL sorguları Repository katmanında.
 */
class ProductController {

    // --- 1. YENİ TAKİP BAŞLAT ---
    async trackProduct(req, res) {
        const { productUrl, targetPrice } = req.body;
        const userId = req.user?.id;
        if (!userId) return res.status(401).json({ message: 'Yetkisiz erişim.' });

        try {
            logger.info('Yeni takip isteği', { userId, productUrl });

            // Scrape
            let scrapedData;
            try {
                scrapedData = await scraperService.scrapeProduct(productUrl);
            } catch (scrErr) {
                if (scrErr.message === 'SITE_NOT_SUPPORTED') {
                    return res.status(400).json({ message: 'product.site_not_supported' });
                }
                throw scrErr;
            }

            if (!scrapedData || scrapedData.price === 0) {
                return res.status(400).json({ message: 'product.price_not_found' });
            }

            // Ürün DB'de var mı?
            let existing = await productRepository.findByUrl(productUrl);
            let productId;

            if (existing) {
                productId = existing.ProductID;
            } else {
                // Siteden domain çıkar
                const domain = new URL(productUrl).hostname.replace('www.', '');
                productId = await productRepository.create({
                    url: productUrl,
                    name: scrapedData.title || 'İsimsiz Ürün',
                    image: scrapedData.image || '',
                    price: scrapedData.price,
                    images: scrapedData.images || [],
                    siteName: domain,
                });
                logger.info('Yeni ürün oluşturuldu', { productId, domain });
            }

            // Zaten takip ediyor mu?
            const alreadyTracked = await productRepository.isTrackedByUser(userId, productId);
            if (alreadyTracked) {
                return res.status(400).json({ message: 'product.already_tracking' });
            }

            // Takip listesine ekle
            await productRepository.addToTracking(userId, productId, targetPrice);
            logger.info('Takip eklendi', { userId, productId, targetPrice });

            return res.status(201).json({ message: 'Takip başarıyla başlatıldı!', productId });

        } catch (err) {
            logger.error('trackProduct hatası', { error: err.message });
            return res.status(500).json({ message: 'Sunucu hatası.', error: err.message });
        }
    }

    // --- 2. TAKİP LİSTEMİ GETİR ---
    async getMyList(req, res) {
        try {
            const list = await productRepository.getMyList(req.user.id);
            return res.status(200).json(list);
        } catch (err) {
            logger.error('getMyList hatası', { error: err.message });
            return res.status(500).json({ message: 'Liste getirilemedi.' });
        }
    }

    // --- 3. ÜRÜN DETAYI ---
    async getProductDetail(req, res) {
        try {
            const product = await productRepository.getDetail(
                parseInt(req.params.id),
                req.user.id
            );
            if (!product) return res.status(404).json({ message: 'Ürün bulunamadı.' });
            return res.status(200).json(product);
        } catch (err) {
            logger.error('getProductDetail hatası', { error: err.message });
            return res.status(500).json({ message: 'Ürün detayı getirilemedi.' });
        }
    }

    // --- 4. HEDEF FİYAT GÜNCELLE ---
    async updateTargetPrice(req, res) {
        const { targetPrice } = req.body;
        try {
            const success = await productRepository.updateTargetPrice(
                parseInt(req.params.id),
                req.user.id,
                parseFloat(targetPrice)
            );
            if (!success) return res.status(404).json({ message: 'Kayıt bulunamadı.' });
            return res.status(200).json({ message: 'Hedef fiyat güncellendi.' });
        } catch (err) {
            logger.error('updateTargetPrice hatası', { error: err.message });
            return res.status(500).json({ message: 'Güncelleme başarısız.' });
        }
    }

    // --- 5. TAKİBİ DURDUR ---
    async deleteProduct(req, res) {
        try {
            const success = await productRepository.removeFromTracking(
                parseInt(req.params.id),
                req.user.id
            );
            if (!success) return res.status(404).json({ message: 'Kayıt bulunamadı veya yetkiniz yok.' });
            return res.status(200).json({ message: 'Takip durduruldu.' });
        } catch (err) {
            logger.error('deleteProduct hatası', { error: err.message });
            return res.status(500).json({ message: 'Silme işlemi başarısız.' });
        }
    }

    // --- 6. FİYAT GEÇMİŞİ ---
    async getPriceHistory(req, res) {
        try {
            // ProductID'yi TrackID'den bul
            const detail = await productRepository.getDetail(parseInt(req.params.id), req.user.id);
            if (!detail) return res.status(404).json({ message: 'Ürün bulunamadı.' });
            const history = await productRepository.getPriceHistory(detail.ProductID);
            return res.status(200).json(history);
        } catch (err) {
            logger.error('getPriceHistory hatası', { error: err.message });
            return res.status(500).json({ message: 'Geçmiş getirilemedi.' });
        }
    }

    // --- 7. FCM TOKEN KAYDET (YENİ) ---
    async saveFcmToken(req, res) {
        const { fcmToken } = req.body;
        if (!fcmToken) return res.status(400).json({ message: 'FCM token gerekli.' });
        try {
            await userRepository.saveFcmToken(req.user.id, fcmToken);
            return res.status(200).json({ message: 'FCM token kaydedildi.' });
        } catch (err) {
            logger.error('saveFcmToken hatası', { error: err.message });
            return res.status(500).json({ message: 'Token kaydedilemedi.' });
        }
    }
}

module.exports = new ProductController();