const { sql } = require('../config/db');
const jwt = require('jsonwebtoken');
// const bcrypt = require('bcryptjs'); // <--- Bunu kapattık (Şifreleme yok)

const generateToken = (user) => {
    return jwt.sign(
        { id: user.UserID, email: user.Email },
        process.env.JWT_SECRET || 'gizli_anahtar',
        { expiresIn: '30d' }
    );
};

// KAYIT OL (ŞİFRELİ DEĞİL, DÜZ METİN)
exports.register = async (req, res) => {
    const { fullName, email, password } = req.body;

    try {
        const pool = await sql.connect();

        // Email kontrolü
        const checkUser = await pool.request()
            .input('Email', sql.NVarChar, email)
            .query('SELECT * FROM Users WHERE Email = @Email');

        if (checkUser.recordset.length > 0) {
            return res.status(400).json({ message: 'Bu e-posta zaten kayıtlı.' });
        }

        // !!! DEĞİŞİKLİK BURADA: Şifreyi hashlemiyoruz, direkt alıyoruz !!!
        const plainPassword = password;

        // Veritabanına kaydet
        await pool.request()
            .input('FullName', sql.NVarChar, fullName)
            .input('Email', sql.NVarChar, email)
            .input('PasswordHash', sql.NVarChar, plainPassword) // Düz şifreyi kaydettik
            .query('INSERT INTO Users (FullName, Email, PasswordHash) VALUES (@FullName, @Email, @PasswordHash)');

        res.status(201).json({ message: 'Kayıt başarılı!' });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Sunucu hatası.' });
    }
};

// GİRİŞ YAP (DÜZ METİN KONTROLÜ)
exports.login = async (req, res) => {
    const { email, password } = req.body;

    try {
        const pool = await sql.connect();

        const result = await pool.request()
            .input('Email', sql.NVarChar, email)
            .query('SELECT * FROM Users WHERE Email = @Email');

        const user = result.recordset[0];

        if (!user) {
            return res.status(400).json({ message: 'Kullanıcı bulunamadı.' });
        }

        // !!! DEĞİŞİKLİK BURADA: Şifreyi bcrypt ile değil, == ile kontrol ediyoruz !!!
        if (password !== user.PasswordHash) {
            return res.status(400).json({ message: 'Şifre hatalı.' });
        }

        const token = generateToken(user);

        res.json({
            token,
            user: {
                id: user.UserID,
                fullName: user.FullName,
                email: user.Email
            }
        });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Sunucu hatası.' });
    }
};

// ŞİFREMİ UNUTTUM (E-POSTA KONTROLÜ)
exports.forgotPassword = async (req, res) => {
    const { email } = req.body;

    if (!email) {
        return res.status(400).json({ message: 'Lütfen e-posta adresinizi girin.' });
    }

    try {
        const pool = await sql.connect();

        const result = await pool.request()
            .input('Email', sql.NVarChar, email)
            .query('SELECT * FROM Users WHERE Email = @Email');

        const user = result.recordset[0];

        if (!user) {
            // Güvenlik açısından "Kullanıcı bulunamadı" demek yerine "E-posta gönderildi" diyebiliriz
            // ama projede şu an hata mesajı göstermek daha iyi.
            return res.status(404).json({ message: 'Bu e-posta adresine kayıtlı bir hesap bulunamadı.' });
        }

        // TODO: İleride Nodemailer veya başka bir servisle e-posta gönderme eklenecek.
        // Şimdilik sadece başarılı yanıt dönüyoruz.

        res.status(200).json({ message: 'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.' });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Sunucu hatası.' });
    }
};