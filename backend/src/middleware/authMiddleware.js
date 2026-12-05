const jwt = require('jsonwebtoken');
const env = require('../config/env');

exports.protect = (req, res, next) => {
    const authHeader = req.headers.authorization;
    let token;

    if (authHeader && authHeader.startsWith('Bearer ')) {
        token = authHeader.slice(7).trim();
    }

    if (!token) {
        return res.status(401).json({ message: 'Giriş yetkiniz yok, token bulunamadı.' });
    }

    try {
        const decoded = jwt.verify(token, env.jwtSecret);
        req.user = decoded;
        return next();
    } catch (_) {
        return res.status(401).json({ message: 'Geçersiz veya süresi dolmuş token.' });
    }
};
