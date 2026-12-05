const scraperService = require('../services/scraperService');
const productRepository = require('../repositories/productRepository');
const userRepository = require('../repositories/userRepository');
const logger = require('../utils/logger');

function parsePositiveInt(value) {
    const parsed = Number.parseInt(value, 10);
    return Number.isInteger(parsed) && parsed > 0 ? parsed : null;
}

/**
 * ProductController
 * Manages HTTP request/response handling; business persistence is delegated to repositories.
 */
class ProductController {
    async trackProduct(req, res) {
        const { productUrl, targetPrice } = req.body;
        const userId = req.user?.id;
        if (!userId) return res.status(401).json({ message: 'Yetkisiz erişim.' });

        let parsedUrl;
        try {
            parsedUrl = new URL(productUrl);
            if (!['http:', 'https:'].includes(parsedUrl.protocol)) {
                return res.status(400).json({ message: 'Geçersiz ürün URL formatı.' });
            }
        } catch (_) {
            return res.status(400).json({ message: 'Geçersiz ürün URL formatı.' });
        }

        const numericTargetPrice = Number.parseFloat(targetPrice);
        if (!Number.isFinite(numericTargetPrice) || numericTargetPrice <= 0) {
            return res.status(400).json({ message: 'Geçerli bir hedef fiyat giriniz.' });
        }

        try {
            logger.info('New track request received', { userId, productUrl });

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

            const existing = await productRepository.findByUrl(productUrl);
            let productId;

            if (existing) {
                productId = existing.ProductID;
            } else {
                const domain = parsedUrl.hostname.replace(/^www\./, '');
                productId = await productRepository.create({
                    url: productUrl,
                    name: scrapedData.title || 'İsimsiz Ürün',
                    image: scrapedData.image || '',
                    price: scrapedData.price,
                    images: scrapedData.images || [],
                    siteName: domain,
                });
                logger.info('Product record created', { productId, domain });
            }

            const alreadyTracked = await productRepository.isTrackedByUser(userId, productId);
            if (alreadyTracked) {
                return res.status(400).json({ message: 'product.already_tracking' });
            }

            await productRepository.addToTracking(userId, productId, numericTargetPrice);
            logger.info('Product added to tracking list', { userId, productId, targetPrice: numericTargetPrice });

            return res.status(201).json({ message: 'Takip başarıyla başlatıldı!', productId });
        } catch (err) {
            logger.error('trackProduct failed', { error: err.message });
            return res.status(500).json({ message: 'Sunucu hatası.' });
        }
    }

    async getMyList(req, res) {
        try {
            const list = await productRepository.getMyList(req.user.id);
            return res.status(200).json(list);
        } catch (err) {
            logger.error('getMyList failed', { error: err.message });
            return res.status(500).json({ message: 'Liste getirilemedi.' });
        }
    }

    async getProductDetail(req, res) {
        const trackId = parsePositiveInt(req.params.id);
        if (!trackId) return res.status(400).json({ message: 'Geçersiz kayıt kimliği.' });

        try {
            const product = await productRepository.getDetail(trackId, req.user.id);
            if (!product) return res.status(404).json({ message: 'Ürün bulunamadı.' });
            return res.status(200).json(product);
        } catch (err) {
            logger.error('getProductDetail failed', { error: err.message });
            return res.status(500).json({ message: 'Ürün detayı getirilemedi.' });
        }
    }

    async updateTargetPrice(req, res) {
        const trackId = parsePositiveInt(req.params.id);
        const targetPrice = Number.parseFloat(req.body.targetPrice);

        if (!trackId) return res.status(400).json({ message: 'Geçersiz kayıt kimliği.' });
        if (!Number.isFinite(targetPrice) || targetPrice <= 0) {
            return res.status(400).json({ message: 'Geçerli bir hedef fiyat giriniz.' });
        }

        try {
            const success = await productRepository.updateTargetPrice(trackId, req.user.id, targetPrice);
            if (!success) return res.status(404).json({ message: 'Kayıt bulunamadı.' });
            return res.status(200).json({ message: 'Hedef fiyat güncellendi.' });
        } catch (err) {
            logger.error('updateTargetPrice failed', { error: err.message });
            return res.status(500).json({ message: 'Güncelleme başarısız.' });
        }
    }

    async deleteProduct(req, res) {
        const trackId = parsePositiveInt(req.params.id);
        if (!trackId) return res.status(400).json({ message: 'Geçersiz kayıt kimliği.' });

        try {
            const success = await productRepository.removeFromTracking(trackId, req.user.id);
            if (!success) return res.status(404).json({ message: 'Kayıt bulunamadı veya yetkiniz yok.' });
            return res.status(200).json({ message: 'Takip durduruldu.' });
        } catch (err) {
            logger.error('deleteProduct failed', { error: err.message });
            return res.status(500).json({ message: 'Silme işlemi başarısız.' });
        }
    }

    async getPriceHistory(req, res) {
        const trackId = parsePositiveInt(req.params.id);
        if (!trackId) return res.status(400).json({ message: 'Geçersiz kayıt kimliği.' });

        try {
            const detail = await productRepository.getDetail(trackId, req.user.id);
            if (!detail) return res.status(404).json({ message: 'Ürün bulunamadı.' });
            const history = await productRepository.getPriceHistory(detail.ProductID);
            return res.status(200).json(history);
        } catch (err) {
            logger.error('getPriceHistory failed', { error: err.message });
            return res.status(500).json({ message: 'Geçmiş getirilemedi.' });
        }
    }

    async saveFcmToken(req, res) {
        const { fcmToken } = req.body;
        if (!fcmToken || typeof fcmToken !== 'string') {
            return res.status(400).json({ message: 'FCM token gerekli.' });
        }

        try {
            await userRepository.saveFcmToken(req.user.id, fcmToken.trim());
            return res.status(200).json({ message: 'FCM token kaydedildi.' });
        } catch (err) {
            logger.error('saveFcmToken failed', { error: err.message });
            return res.status(500).json({ message: 'Token kaydedilemedi.' });
        }
    }
}

module.exports = new ProductController();
