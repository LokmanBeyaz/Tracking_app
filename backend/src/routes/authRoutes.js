const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { protect } = require('../middleware/authMiddleware');

// POST http://localhost:3000/api/auth/register
router.post('/register', authController.register);

// POST http://localhost:3000/api/auth/login
router.post('/login', authController.login);

// POST http://localhost:3000/api/auth/forgot-password
router.post('/forgot-password', authController.forgotPassword);

// GET http://localhost:3000/api/auth/reset-password
router.get('/reset-password', authController.renderResetPasswordPage);

// POST http://localhost:3000/api/auth/reset-password
router.post('/reset-password', authController.resetPassword);

// PUT http://localhost:3000/api/auth/profile
router.put('/profile', protect, authController.updateProfile);

module.exports = router;