const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const env = require('../config/env');
const userRepository = require('../repositories/userRepository');
const { sendPasswordResetEmail } = require('../utils/emailService');
const logger = require('../utils/logger');

const BCRYPT_SALT_ROUNDS = 10;
const RESET_TOKEN_PATTERN = /^[a-f0-9]{64}$/i;

function generateToken(user) {
    return jwt.sign(
        { id: user.UserID, email: user.Email },
        env.jwtSecret,
        { expiresIn: env.jwtExpiresIn }
    );
}

exports.register = async (req, res) => {
    const { fullName, email, password } = req.body;

    if (!fullName || !email || !password) {
        return res.status(400).json({ message: 'Ad soyad, e-posta ve şifre gereklidir.' });
    }

    if (String(password).length < 6) {
        return res.status(400).json({ message: 'Şifre en az 6 karakter olmalıdır.' });
    }

    try {
        const normalizedEmail = String(email).trim().toLowerCase();
        const existingUser = await userRepository.findByEmail(normalizedEmail);
        if (existingUser) {
            return res.status(400).json({ message: 'Bu e-posta zaten kayıtlı.' });
        }

        const passwordHash = await bcrypt.hash(String(password), BCRYPT_SALT_ROUNDS);
        await userRepository.create({
            fullName: String(fullName).trim(),
            email: normalizedEmail,
            passwordHash,
        });

        return res.status(201).json({ message: 'Kayıt başarılı!' });
    } catch (err) {
        logger.error('authController.register failed', { error: err.message });
        return res.status(500).json({ message: 'Sunucu hatası.' });
    }
};

exports.login = async (req, res) => {
    const { email, password } = req.body;

    if (!email || !password) {
        return res.status(400).json({ message: 'E-posta ve şifre gereklidir.' });
    }

    try {
        const normalizedEmail = String(email).trim().toLowerCase();
        const user = await userRepository.findByEmail(normalizedEmail);
        if (!user) {
            return res.status(400).json({ message: 'E-posta veya şifre hatalı.' });
        }

        const isPasswordValid = await bcrypt.compare(String(password), String(user.PasswordHash || ''));
        if (!isPasswordValid) {
            return res.status(400).json({ message: 'E-posta veya şifre hatalı.' });
        }

        const token = generateToken(user);

        return res.json({
            token,
            user: {
                id: user.UserID,
                fullName: user.FullName,
                email: user.Email,
            },
        });
    } catch (err) {
        logger.error('authController.login failed', { error: err.message });
        return res.status(500).json({ message: 'Sunucu hatası.' });
    }
};

exports.forgotPassword = async (req, res) => {
    const { email } = req.body;

    if (!email) {
        return res.status(400).json({ message: 'Lütfen e-posta adresinizi girin.' });
    }

    try {
        const normalizedEmail = String(email).trim().toLowerCase();
        const user = await userRepository.findByEmail(normalizedEmail);

        if (!user) {
            return res.status(404).json({ message: 'Bu e-posta adresine kayıtlı bir hesap bulunamadı.' });
        }

        const todayStart = new Date();
        todayStart.setHours(0, 0, 0, 0);

        const requestCount = await userRepository.countResetRequestsSince(user.UserID, todayStart);
        if (requestCount >= 3) {
            return res.status(429).json({
                message: 'Günlük şifre sıfırlama limitine ulaştınız (Maks. 3 deneme). Lütfen yarın tekrar deneyin.',
            });
        }

        const resetToken = crypto.randomBytes(32).toString('hex');
        const expirationDate = new Date(Date.now() + 60 * 60 * 1000);

        await userRepository.createResetToken({
            userId: user.UserID,
            token: resetToken,
            expirationDate,
        });

        const resetLink = `${env.appBaseUrl}/api/auth/reset-password?token=${resetToken}`;
        const emailSent = await sendPasswordResetEmail(user.Email, resetLink);

        if (emailSent) {
            return res.status(200).json({ message: 'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.' });
        }

        return res.status(500).json({ message: 'E-posta gönderilirken bir hata oluştu. Lütfen tekrar deneyin.' });
    } catch (err) {
        logger.error('authController.forgotPassword failed', { error: err.message });
        return res.status(500).json({ message: 'Sunucu hatası.' });
    }
};

exports.renderResetPasswordPage = async (req, res) => {
    const token = typeof req.query.token === 'string' ? req.query.token.trim() : '';

    if (!token || !RESET_TOKEN_PATTERN.test(token)) {
        return res.status(400).send('<h1>Geçersiz İstek</h1><p>Şifre sıfırlama bağlantısında geçerli token bulunamadı.</p>');
    }

    try {
        const resetRecord = await userRepository.findValidResetToken(token);

        if (!resetRecord) {
            return res.status(400).send(`
                <h1 style="color:red;">Geçersiz veya Süresi Dolmuş Bağlantı</h1>
                <p>Bu bağlantı önceden kullanılmış olabilir veya geçerlilik süresi (1 saat) dolmuş olabilir.</p>
                <p>Lütfen mobil uygulamadaki "Şifremi Unuttum" ekranından yeni bir bağlantı talep edin.</p>
            `);
        }

        const html = `
        <!DOCTYPE html>
        <html lang="tr">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Şifre Sıfırlama</title>
            <style>
                :root {
                    --bg-color: #f4f4f9;
                    --card-bg: white;
                    --text-color: #333;
                    --input-border: #ccc;
                    --input-bg: white;
                }
                @media (prefers-color-scheme: dark) {
                    :root {
                        --bg-color: #121212;
                        --card-bg: #1e1e1e;
                        --text-color: #f4f4f9;
                        --input-border: #444;
                        --input-bg: #2c2c2c;
                    }
                }
                body { font-family: Arial, sans-serif; background-color: var(--bg-color); color: var(--text-color); display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
                .container { background: var(--card-bg); padding: 30px; border-radius: 10px; box-shadow: 0 4px 8px rgba(0,0,0,0.2); width: 100%; max-width: 400px; text-align: center; }
                h2 { margin-bottom: 20px; }
                .input-group { position: relative; margin: 15px 0; }
                input { width: 100%; padding: 12px; border: 1px solid var(--input-border); background-color: var(--input-bg); color: var(--text-color); border-radius: 5px; font-size: 16px; box-sizing: border-box; }
                .toggle-password { position: absolute; right: 15px; top: 12px; cursor: pointer; color: #888; font-size: 18px; user-select: none; }
                button { background-color: #4CAF50; color: white; padding: 12px; border: none; border-radius: 5px; cursor: pointer; width: 100%; font-size: 16px; font-weight: bold; margin-top: 10px; }
                button:hover { background-color: #45a049; }
                .message { margin-top: 15px; font-size: 14px; }
                .app-button { display:inline-block; margin-top:15px; background:#2D7BFE; color:white; padding:12px 20px; text-decoration:none; border-radius:5px; width:100%; box-sizing:border-box; font-weight: bold; }
            </style>
        </head>
        <body>
            <div class="container" id="formContainer">
                <h2>Yeni Şifre Belirleme</h2>
                <form id="resetForm">
                    <input type="hidden" id="token" value="${token}">
                    <div class="input-group">
                        <input type="password" id="newPassword" placeholder="Yeni Şifreniz (En az 6 karakter)" required minlength="6">
                        <span class="toggle-password" onclick="toggleVisibility('newPassword', this)">👁️</span>
                    </div>
                    <div class="input-group">
                        <input type="password" id="confirmPassword" placeholder="Şifrenizi Tekrar Girin" required minlength="6">
                        <span class="toggle-password" onclick="toggleVisibility('confirmPassword', this)">👁️</span>
                    </div>
                    <button type="submit">Şifreyi Güncelle</button>
                    <div id="message" class="message"></div>
                </form>
            </div>
            <script>
                function toggleVisibility(inputId, icon) {
                    const input = document.getElementById(inputId);
                    if (input.type === "password") {
                        input.type = "text";
                        icon.innerText = "🙈";
                    } else {
                        input.type = "password";
                        icon.innerText = "👁️";
                    }
                }

                document.getElementById('resetForm').addEventListener('submit', async (e) => {
                    e.preventDefault();
                    const tokenValue = document.getElementById('token').value;
                    const password = document.getElementById('newPassword').value;
                    const confirm = document.getElementById('confirmPassword').value;
                    const msgDiv = document.getElementById('message');

                    if (password !== confirm) {
                        msgDiv.style.color = 'red';
                        msgDiv.innerText = 'Girdiğiniz şifreler eşleşmiyor.';
                        return;
                    }

                    if (password.length < 6) {
                        msgDiv.style.color = 'red';
                        msgDiv.innerText = 'Şifre en az 6 karakter olmalıdır.';
                        return;
                    }

                    try {
                        const response = await fetch('/api/auth/reset-password', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ token: tokenValue, newPassword: password })
                        });
                        const data = await response.json();

                        if (response.ok) {
                            document.getElementById('formContainer').innerHTML = \`
                                <h2 style="color: #4CAF50;">Başarılı</h2>
                                <p>Şifreniz başarıyla değiştirildi.</p>
                                <a href="trackingapp://app/reset-success" class="app-button">Uygulamaya Dön</a>
                            \`;
                            setTimeout(() => {
                                window.location.href = "trackingapp://app/reset-success";
                            }, 500);
                        } else {
                            msgDiv.style.color = 'red';
                            msgDiv.innerText = data.message || 'Bir hata oluştu.';
                        }
                    } catch (_) {
                        msgDiv.style.color = 'red';
                        msgDiv.innerText = 'Sunucu bağlantı hatası.';
                    }
                });
            </script>
        </body>
        </html>
        `;

        return res.status(200).send(html);
    } catch (err) {
        logger.error('authController.renderResetPasswordPage failed', { error: err.message });
        return res.status(500).send('<h1>Sunucu Hatası</h1><p>Sayfa yüklenirken bir problem oluştu.</p>');
    }
};

exports.resetPassword = async (req, res) => {
    const { token, newPassword } = req.body;

    if (!token || !newPassword || !RESET_TOKEN_PATTERN.test(String(token))) {
        return res.status(400).json({ message: 'Geçerli token ve yeni şifre gereklidir.' });
    }

    if (String(newPassword).length < 6) {
        return res.status(400).json({ message: 'Şifre en az 6 karakter olmalıdır.' });
    }

    try {
        const resetRecord = await userRepository.findValidResetToken(String(token));
        if (!resetRecord) {
            return res.status(400).json({ message: 'Geçersiz veya süresi dolmuş bağlantı.' });
        }

        const passwordHash = await bcrypt.hash(String(newPassword), BCRYPT_SALT_ROUNDS);
        await userRepository.resetPasswordWithToken({
            userId: resetRecord.UserID,
            tokenId: resetRecord.TokenID,
            passwordHash,
        });

        return res.status(200).json({ message: 'Şifreniz başarıyla değiştirildi.' });
    } catch (err) {
        logger.error('authController.resetPassword failed', { error: err.message });
        return res.status(500).json({ message: 'Sunucu hatası.' });
    }
};

exports.updateProfile = async (req, res) => {
    const userId = req.user.id;
    const { fullName, newPassword } = req.body;

    try {
        const user = await userRepository.findById(userId);
        if (!user) {
            return res.status(404).json({ message: 'Kullanıcı bulunamadı.' });
        }

        if (user.LastProfileUpdate) {
            const todayStart = new Date();
            todayStart.setHours(0, 0, 0, 0);

            if (new Date(user.LastProfileUpdate) >= todayStart) {
                return res.status(429).json({
                    message: 'Profil bilgilerinizi günde yalnızca 1 kez değiştirebilirsiniz.',
                });
            }
        }

        const trimmedName = typeof fullName === 'string' && fullName.trim() !== ''
            ? fullName.trim()
            : null;
        let passwordHash = null;

        if (typeof newPassword === 'string' && newPassword.trim() !== '') {
            if (newPassword.trim().length < 6) {
                return res.status(400).json({ message: 'Şifre en az 6 karakter olmalıdır.' });
            }
            passwordHash = await bcrypt.hash(newPassword.trim(), BCRYPT_SALT_ROUNDS);
        }

        const updated = await userRepository.updateProfile({
            userId,
            fullName: trimmedName,
            passwordHash,
            updatedAt: new Date(),
        });

        if (!updated) {
            return res.status(400).json({ message: 'Güncellenecek geçerli bir veri sağlanmadı.' });
        }

        return res.status(200).json({ message: 'Profil bilgileriniz başarıyla güncellendi.' });
    } catch (err) {
        logger.error('authController.updateProfile failed', { error: err.message });
        return res.status(500).json({ message: 'Sunucu hatası.' });
    }
};
