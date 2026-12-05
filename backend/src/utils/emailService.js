const nodemailer = require('nodemailer');
const env = require('../config/env');
const logger = require('./logger');

let transporter = null;

async function initializeTransporter() {
    if (transporter) return transporter;

    if (env.smtp.host && env.smtp.user && env.smtp.pass) {
        transporter = nodemailer.createTransport({
            host: env.smtp.host,
            port: env.smtp.port,
            secure: env.smtp.secure,
            auth: {
                user: env.smtp.user,
                pass: env.smtp.pass,
            },
        });
        logger.info('Email transporter configured with SMTP.', { host: env.smtp.host });
        return transporter;
    }

    const testAccount = await nodemailer.createTestAccount();
    transporter = nodemailer.createTransport({
        host: 'smtp.ethereal.email',
        port: 587,
        secure: false,
        auth: {
            user: testAccount.user,
            pass: testAccount.pass,
        },
    });
    logger.info('Email transporter initialized with Ethereal test account (development mode).');
    return transporter;
}

/**
 * Sends a password reset email to the requested recipient.
 * @param {string} toEmail
 * @param {string} resetLink
 * @returns {Promise<boolean>}
 */
async function sendPasswordResetEmail(toEmail, resetLink) {
    try {
        const mailTransporter = await initializeTransporter();

        const info = await mailTransporter.sendMail({
            from: env.smtp.from,
            to: toEmail,
            subject: 'Şifre Sıfırlama İsteği',
            html: `
        <div style="font-family: Arial, sans-serif; padding: 20px; color: #333;">
          <h2 style="color: #4CAF50;">Şifre Sıfırlama Onayı</h2>
          <p>Merhaba,</p>
          <p>Hesabınızın şifresini sıfırlamak için bir talepte bulundunuz.
          Aşağıdaki bağlantıya tıklayarak yeni şifrenizi belirleyebilirsiniz.</p>
          <div style="margin: 30px 0;">
            <a href="${resetLink}" style="background-color: #4CAF50; color: white; padding: 12px 20px; text-decoration: none; border-radius: 5px; font-weight: bold;">Şifremi Yenile</a>
          </div>
          <p style="font-size: 12px; color: #666;">Bağlantı çalışmazsa aşağıdaki adresi tarayıcınıza yapıştırın:</p>
          <p style="font-size: 12px; background: #eee; padding: 10px; word-wrap: break-word;">${resetLink}</p>
          <p style="margin-top: 30px; font-size: 12px; color: #999;">Bu isteği siz yapmadıysanız bu e-postayı dikkate almayın.</p>
        </div>
      `,
        });

        const previewUrl = nodemailer.getTestMessageUrl(info);
        logger.info('Password reset email sent', {
            recipient: toEmail,
            ...(previewUrl ? { previewUrl } : {}),
        });
        return true;
    } catch (error) {
        logger.error('Failed to send password reset email', { error: error.message });
        return false;
    }
}

module.exports = {
    sendPasswordResetEmail,
};
