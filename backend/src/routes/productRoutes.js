const express = require('express');
const router = express.Router();
const productController = require('../controllers/productController');
const { protect } = require('../middleware/authMiddleware.js');

// --- ÜRÜN ROTLARI ---
router.get('/my-list', protect, productController.getMyList);
router.post('/track', protect, productController.trackProduct);
router.post('/scrape', productController.scrapeOnly);          // Anlık scrape (auth gerekmez)

router.put('/:id/target-price', protect, productController.updateTargetPrice);
router.delete('/:id', protect, productController.deleteProduct);

// --- GEÇMİŞ ROTU ---
router.get('/:id', protect, productController.getProductDetail);
router.get('/:id/history', protect, productController.getProductHistory);

module.exports = router;