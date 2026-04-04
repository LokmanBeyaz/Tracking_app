const winston = require('winston');
const path = require('path');
const fs = require('fs');

// logs/ klasörü yoksa oluştur
const logsDir = path.join(__dirname, '../../logs');
if (!fs.existsSync(logsDir)) fs.mkdirSync(logsDir, { recursive: true });

/**
 * Merkezi Logger Servisi (Winston)
 * Tüm logları hem konsola hem dosyaya yazar.
 * Seviyeler: error > warn > info > debug
 */
const logger = winston.createLogger({
    level: process.env.LOG_LEVEL || 'info',
    format: winston.format.combine(
        winston.format.timestamp({ format: 'YYYY-MM-DD HH:mm:ss' }),
        winston.format.errors({ stack: true }),
        winston.format.json()
    ),
    defaultMeta: { service: 'price-tracker' },
    transports: [
        // Konsol (renkli, okunabilir)
        new winston.transports.Console({
            format: winston.format.combine(
                winston.format.colorize(),
                winston.format.printf(({ timestamp, level, message, ...meta }) => {
                    const extras = Object.keys(meta).length && meta.service !== 'price-tracker'
                        ? ` | ${JSON.stringify(meta)}`
                        : '';
                    return `${timestamp} [${level}]: ${message}${extras}`;
                })
            ),
        }),
        // Genel log dosyası
        new winston.transports.File({
            filename: path.join(logsDir, 'app.log'),
            maxsize: 5 * 1024 * 1024, // 5MB
            maxFiles: 5,
            tailable: true,
        }),
        // Sadece hata logları
        new winston.transports.File({
            filename: path.join(logsDir, 'error.log'),
            level: 'error',
            maxsize: 5 * 1024 * 1024,
            maxFiles: 5,
        }),
    ],
});

module.exports = logger;
