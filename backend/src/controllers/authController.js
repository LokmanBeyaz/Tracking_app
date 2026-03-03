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

// Gerekli kütüphaneler dosyanın başına eklenecek, bu yüzden burada require edelim (Eğer yukarıda eklendiyse daha sonra toparlanabilir, şu an sorunsuz çalışması için const { sendPasswordResetEmail } kullanacağız)
const crypto = require('crypto');
const { sendPasswordResetEmail } = require('../utils/emailService');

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
            return res.status(404).json({ message: 'Bu e-posta adresine kayıtlı bir hesap bulunamadı.' });
        }

        // Günlük 3 defa sınırı kontrolü
        const todayStart = new Date();
        todayStart.setHours(0, 0, 0, 0);

        const tokenCheckResult = await pool.request()
            .input('UserID', sql.Int, user.UserID)
            .input('TodayStart', sql.DateTime, todayStart)
            .query('SELECT COUNT(*) as RequestCount FROM PasswordResetTokens WHERE UserID = @UserID AND CreatedAt >= @TodayStart');

        const requestCount = tokenCheckResult.recordset[0].RequestCount;

        if (requestCount >= 3) {
            return res.status(429).json({ message: 'Günlük şifre sıfırlama limitine ulaştınız (Maks. 3 deneme). Lütfen yarın tekrar deneyin.' });
        }

        // 1) Rastgele Token Üret
        const resetToken = crypto.randomBytes(32).toString('hex');
        // Token'ın geçerlilik süresi (Şu andan itibaren 1 saat)
        const expirationDate = new Date();
        expirationDate.setHours(expirationDate.getHours() + 1);

        // 2) Veritabanına Kaydet (PasswordResetTokens tablosu)
        await pool.request()
            .input('UserID', sql.Int, user.UserID)
            .input('Token', sql.NVarChar, resetToken)
            .input('ExpirationDate', sql.DateTime, expirationDate)
            .query(`
                INSERT INTO PasswordResetTokens (UserID, Token, ExpirationDate, IsUsed) 
                VALUES (@UserID, @Token, @ExpirationDate, 0)
            `);

        // 3) E-posta Gönder
        // Uygulamanızın backend portu 3000 üzerinde olduğu için reset linkimiz bu şekilde olacak:
        const resetLink = `http://localhost:3000/api/auth/reset-password?token=${resetToken}`;

        const emailSent = await sendPasswordResetEmail(user.Email, resetLink);

        if (emailSent) {
            return res.status(200).json({ message: 'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.' });
        } else {
            return res.status(500).json({ message: 'E-posta gönderilirken bir hata oluştu. Lütfen tekrar deneyin.' });
        }

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Sunucu hatası.' });
    }
};

// ŞİFRE SIFIRLAMA SAYFASI (GET HTML FORMU)
exports.renderResetPasswordPage = async (req, res) => {
    const { token } = req.query;

    if (!token) {
        return res.status(400).send('<h1>Geçersiz İstek</h1><p>Şifre sıfırlama bağlantısında token eksik.</p>');
    }

    try {
        const pool = await sql.connect();

        // Token geçerli mi, süresi dolmuş mu ve kullanılmış mı kontrolü
        const result = await pool.request()
            .input('Token', sql.NVarChar, token)
            .query('SELECT * FROM PasswordResetTokens WHERE Token = @Token AND IsUsed = 0 AND ExpirationDate > GETDATE()');

        const resetRecord = result.recordset[0];

        if (!resetRecord) {
            return res.status(400).send(`
                <h1 style="color:red;">Geçersiz veya Süresi Dolmuş Bağlantı</h1>
                <p>Bu bağlantı önceden kullanılmış olabilir veya geçerlilik süresi (1 saat) dolmuş olabilir.</p>
                <p>Lütfen mobil uygulamadaki "Şifremi Unuttum" ekranından yeni bir bağlantı talep edin.</p>
            `);
        }

        // Token geçerliyse HTML formu render et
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
                        icon.innerText = "🙈"; // Gizle ikonu
                    } else {
                        input.type = "password";
                        icon.innerText = "👁️"; // Göster ikonu
                    }
                }

                document.getElementById('resetForm').addEventListener('submit', async (e) => {
                    e.preventDefault();
                    
                    const token = document.getElementById('token').value;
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
                            body: JSON.stringify({ token, newPassword: password })
                        });

                        const data = await response.json();

                        if (response.ok) {
                            document.getElementById('formContainer').innerHTML = \`
                                <h2 style="color: #4CAF50;">✅ Başarılı</h2>
                                <p>Şifreniz başarıyla değiştirildi.</p>
                                <a href="trackingapp://app/reset-success" class="app-button">Uygulamaya Dön</a>
                            \`;
                            // Mobil uygulamaya geri döndürme tetikleyicisi
                            setTimeout(() => {
                                window.location.href = "trackingapp://app/reset-success";
                            }, 500);
                        } else {
                            msgDiv.style.color = 'red';
                            msgDiv.innerText = data.message || 'Bir hata oluştu.';
                        }
                    } catch (err) {
                        msgDiv.style.color = 'red';
                        msgDiv.innerText = 'Sunucu bağlantı hatası.';
                    }
                });
            </script>
        </body>
        </html>
        `;

        res.status(200).send(html);

    } catch (err) {
        console.error(err);
        res.status(500).send('<h1>Sunucu Hatası</h1><p>Sayfa yüklenirken bir problem oluştu.</p>');
    }
};

// YENİ ŞİFREYİ KAYDETME (POST)
exports.resetPassword = async (req, res) => {
    const { token, newPassword } = req.body;

    if (!token || !newPassword) {
        return res.status(400).json({ message: 'Token ve yeni şifre gereklidir.' });
    }

    try {
        const pool = await sql.connect();

        // Token geçerliliğini tekrar kontrol et
        const result = await pool.request()
            .input('Token', sql.NVarChar, token)
            .query('SELECT * FROM PasswordResetTokens WHERE Token = @Token AND IsUsed = 0 AND ExpirationDate > GETDATE()');

        const resetRecord = result.recordset[0];

        if (!resetRecord) {
            return res.status(400).json({ message: 'Geçersiz veya süresi dolmuş bağlantı.' });
        }

        // Şifre güncellemelerini Transaction (İşlem) ile yapalım
        const transaction = new sql.Transaction(pool);
        await transaction.begin();

        try {
            // INFO: Normalde passwordHash için bcrypt kullanılır ama projedeki mevcut yapıya uyuyoruz:
            const plainPassword = newPassword;

            // 1. Users tablosunu güncelle
            await transaction.request()
                .input('UserID', sql.Int, resetRecord.UserID)
                .input('NewPass', sql.NVarChar, plainPassword)
                .query('UPDATE Users SET PasswordHash = @NewPass WHERE UserID = @UserID');

            // 2. Token'ı IsUsed = 1 Yap
            await transaction.request()
                .input('TokenID', sql.Int, resetRecord.TokenID)
                .query('UPDATE PasswordResetTokens SET IsUsed = 1 WHERE TokenID = @TokenID');

            await transaction.commit();

            return res.status(200).json({ message: 'Şifreniz başarıyla değiştirildi.' });

        } catch (trxErr) {
            await transaction.rollback();
            throw trxErr;
        }

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Sunucu hatası.' });
    }
};

// PROFIL GÜNCELLEME (GÜNDE 1 KERE MANTIKLI)
exports.updateProfile = async (req, res) => {
    // protect middleware'inden req.user.id gelir
    const userId = req.user.id;
    const { fullName, newPassword } = req.body;

    try {
        const pool = await sql.connect();

        // Kullanıcının mevcut bilgilerini ve son güncelleme tarihini kontrol et
        const userResult = await pool.request()
            .input('UserID', sql.Int, userId)
            .query('SELECT LastProfileUpdate FROM Users WHERE UserID = @UserID');

        const user = userResult.recordset[0];

        if (!user) {
            return res.status(404).json({ message: 'Kullanıcı bulunamadı.' });
        }

        // Günlük 1 defa sınırı kontrolü
        if (user.LastProfileUpdate) {
            const todayStart = new Date();
            todayStart.setHours(0, 0, 0, 0);

            if (user.LastProfileUpdate >= todayStart) {
                return res.status(429).json({ message: 'Profil bilgilerinizi günde yalnızca 1 kez değiştirebilirsiniz.' });
            }
        }

        // Güncelleme sorgusunu dinamik oluştur (Sadece gelenleri güncelle)
        let updateQueries = [];
        let reqInstance = pool.request()
            .input('UserID', sql.Int, userId)
            .input('Now', sql.DateTime, new Date());

        if (fullName && fullName.trim() !== '') {
            updateQueries.push('FullName = @FullName');
            reqInstance = reqInstance.input('FullName', sql.NVarChar, fullName);
        }

        if (newPassword && newPassword.trim() !== '') {
            updateQueries.push('PasswordHash = @PasswordHash');
            // Projeye özel: Düz metin olarak şifreyi kaydediyoruz
            reqInstance = reqInstance.input('PasswordHash', sql.NVarChar, newPassword);
        }

        if (updateQueries.length === 0) {
            return res.status(400).json({ message: 'Güncellenecek geçerli bir veri sağlanmadı.' });
        }

        updateQueries.push('LastProfileUpdate = @Now');

        const updateStr = updateQueries.join(', ');

        await reqInstance.query(`UPDATE Users SET ${updateStr} WHERE UserID = @UserID`);

        res.status(200).json({ message: 'Profil bilgileriniz başarıyla güncellendi.' });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Sunucu hatası.' });
    }
};