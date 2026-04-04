const express = require('express');
const router = express.Router();
const productController = require('../controllers/productController');
const { protect } = require('../middleware/authMiddleware.js');

// --- ÜRÜN ROTLARI ---
router.post('/track', protect, (req, res) => productController.trackProduct(req, res));
router.get('/my-list', protect, (req, res) => productController.getMyList(req, res));

// FCM Token kaydet (mobil ve web push için)
router.put('/fcm-token', protect, (req, res) => productController.saveFcmToken(req, res));

router.put('/:id/target-price', protect, (req, res) => productController.updateTargetPrice(req, res));
router.delete('/:id', protect, (req, res) => productController.deleteProduct(req, res));

// Detay ve geçmiş (trackId üzerinden)
router.get('/:id/history', protect, (req, res) => productController.getPriceHistory(req, res));
router.get('/:id', protect, (req, res) => productController.getProductDetail(req, res));

module.exports = router;