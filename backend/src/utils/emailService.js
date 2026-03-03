const nodemailer = require('nodemailer');

// Test ortamı için Ethereal Email yapılandırması (Geliştirme aşamasında kullanılır)
// Daha sonra canlıya alırken kendi SMTP (Gmail, Outlook vb.) ayarlarınızla değiştirebilirsiniz.

let transporter;

const initializeTransporter = async () => {
    if (transporter) return transporter;

    // Gerçek bir e-posta atmak istenirse .env'den alınabilir, 
    // Şimdilik test amaçlı her sunucu başladığında sahte hesap oluşturuyoruz:
    let testAccount = await nodemailer.createTestAccount();

    transporter = nodemailer.createTransport({
        host: "smtp.ethereal.email",
        port: 587,
        secure: false, // TLS
        auth: {
            user: testAccount.user, // Üretilen test kullanıcısı
            pass: testAccount.pass, // Üretilen test şifresi
        },
    });

    console.log("📨 [E-Posta Servisi] Ethereal Test Hesabı Aktif.");
    return transporter;
};

/**
 * Şifre sıfırlama e-postası gönderir.
 * @param {string} toEmail Gönderilecek e-posta adresi
 * @param {string} resetLink İçindeki tıklanabilir bağlantı
 */
const sendPasswordResetEmail = async (toEmail, resetLink) => {
    try {
        const mailTransporter = await initializeTransporter();

        const info = await mailTransporter.sendMail({
            from: '"Fiyat Takip Uygulaması" <noreply@fiyattakip.com>',
            to: toEmail,
            subject: "Şifre Sıfırlama İsteği",
            html: `
        <div style="font-family: Arial, sans-serif; padding: 20px; color: #333;">
          <h2 style="color: #4CAF50;">Şifre Sıfırlama Onayı</h2>
          <p>Merhaba,</p>
          <p>Hesabınızın şifresini sıfırlamak için bir talepte bulundunuz. 
          Aşağıdaki bağlantıya tıklayarak yeni şifrenizi belirleyebilirsiniz.</p>
          <div style="margin: 30px 0;">
            <a href="${resetLink}" style="background-color: #4CAF50; color: white; padding: 12px 20px; text-decoration: none; border-radius: 5px; font-weight: bold;">Şifremi Yenile</a>
          </div>
          <p style="font-size: 12px; color: #666;">Bu penceriyi kapatırsanız ya da bağlantı çalışmazsa, aşağıdaki linki kopyalayıp tarayıcınıza yapıştırın:</p>
          <p style="font-size: 12px; background: #eee; padding: 10px; word-wrap: break-word;">${resetLink}</p>
          <p style="margin-top: 30px; font-size: 12px; color: #999;">Eğer bu isteği siz yapmadıysanız lütfen bu e-postayı dikkate almayın.</p>
        </div>
      `,
        });

        console.log("======= 📨 E-POSTA GÖNDERİLDİ =======");
        console.log("Alıcı:", toEmail);
        // Ethereal sistemi e-postayı fiziksel olarak atmak yerine bir URL oluşturur, ekrandan görebiliriz:
        console.log("ÖN İZLEME URL'si: %s", nodemailer.getTestMessageUrl(info));
        console.log("=====================================");

        return true;
    } catch (error) {
        console.error("E-Posta Gönderme Hatası:", error);
        return false;
    }
};

module.exports = {
    sendPasswordResetEmail
};
