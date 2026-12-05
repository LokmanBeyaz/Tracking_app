require('dotenv').config();

const isProduction = process.env.NODE_ENV === 'production';

function getJwtSecret() {
    const secret = process.env.JWT_SECRET;
    if (secret && secret.trim().length > 0) {
        return secret.trim();
    }
    if (isProduction) {
        throw new Error('JWT_SECRET environment variable must be set in production.');
    }
    return 'dev-only-insecure-jwt-secret-change-in-env';
}

const env = {
    nodeEnv: process.env.NODE_ENV || 'development',
    isProduction,
    port: parseInt(process.env.PORT || '3000', 10),
    appBaseUrl: (process.env.APP_BASE_URL || 'http://localhost:3000').replace(/\/+$/, ''),
    logLevel: process.env.LOG_LEVEL || 'info',
    jwtSecret: getJwtSecret(),
    jwtExpiresIn: process.env.JWT_EXPIRES_IN || '30d',
    db: {
        server: process.env.DB_SERVER || '',
        database: process.env.DB_NAME || '',
        user: process.env.DB_USER || '',
        password: process.env.DB_PASSWORD || '',
        encrypt: process.env.DB_ENCRYPT === 'true',
        trustServerCertificate: process.env.DB_TRUST_SERVER_CERT !== 'false',
    },
    smtp: {
        host: process.env.SMTP_HOST || '',
        port: parseInt(process.env.SMTP_PORT || '587', 10),
        secure: process.env.SMTP_SECURE === 'true',
        user: process.env.EMAIL_USER || '',
        pass: process.env.EMAIL_PASS || '',
        from: process.env.EMAIL_FROM || '"Price Tracker" <noreply@example.com>',
    },
    firebaseServiceAccountPath: process.env.FIREBASE_SERVICE_ACCOUNT_PATH || '',
};

module.exports = env;
