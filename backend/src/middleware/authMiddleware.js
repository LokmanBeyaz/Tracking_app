const jwt = require('jsonwebtoken');

exports.protect = (req, res, next) => {
    let token;

    // Flutter'dan gelen istekte 'Authorization: Bearer <token>' başlığı var mı diye bak
    if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
        token = req.headers.authorization.split(' ')[1]; // "Bearer" kelimesini at, sadece token'ı al
    }

    // Token yoksa içeri alma
    if (!token) {
        return res.status(401).json({ message: 'Giriş yetkiniz yok, token bulunamadı.' });
    }

    try {
        // Token'ı çöz ve kim olduğunu anla (authController.js'deki 'gizli_anahtar' ile aynı olmalı)
        const decoded = jwt.verify(token, process.env.JWT_SECRET || 'gizli_anahtar');
        
        // Kullanıcı bilgilerini (ID, Email) isteğin içine yerleştir ki diğer dosyalar bilsin
        req.user = decoded;
        
        // Sorun yok, işleme devam et
        next();
    } catch (error) {
        return res.status(401).json({ message: 'Geçersiz veya süresi dolmuş token.' });
    }
};