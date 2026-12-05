const express = require('express');
const cors = require('cors');
const env = require('./src/config/env');
const { connectDB, closeDB } = require('./src/config/db');
const logger = require('./src/utils/logger');
const { protect } = require('./src/middleware/authMiddleware');
const authRoutes = require('./src/routes/authRoutes');
const productRoutes = require('./src/routes/productRoutes');
const notificationRoutes = require('./src/routes/notificationRoutes');
const { startCronJob, checkPrices } = require('./src/jobs/priceCheckJob');

const app = express();

app.use(cors());
app.use(express.json());

app.get('/health', (_req, res) => {
    res.status(200).json({
        status: 'ok',
        environment: env.nodeEnv,
        timestamp: new Date().toISOString(),
    });
});

app.use('/api/auth', authRoutes);
app.use('/api/products', productRoutes);
app.use('/api/notifications', notificationRoutes);

if (!env.isProduction) {
    app.post('/api/dev/trigger-price-check', protect, (_req, res) => {
        logger.info('Manual price check triggered in non-production mode.');
        checkPrices();
        res.status(202).json({ message: 'Price check job triggered.' });
    });
}

app.use((_req, res) => {
    res.status(404).json({ message: 'Endpoint bulunamadı.' });
});

app.use((err, _req, res, _next) => {
    logger.error('Unhandled Express error', { error: err.message });
    res.status(500).json({ message: 'Sunucu hatası.' });
});

async function bootstrap() {
    try {
        await connectDB();
        startCronJob();

        const server = app.listen(env.port, () => {
            logger.info(`Server running on ${env.appBaseUrl}`, { port: env.port, env: env.nodeEnv });
        });

        const shutdown = async (signal) => {
            logger.info(`Received ${signal}. Shutting down gracefully...`);
            server.close(async () => {
                await closeDB();
                process.exit(0);
            });
        };

        process.on('SIGINT', () => shutdown('SIGINT'));
        process.on('SIGTERM', () => shutdown('SIGTERM'));
    } catch (err) {
        logger.error('Failed to start server', { error: err.message });
        process.exit(1);
    }
}

if (require.main === module) {
    bootstrap();
}

module.exports = app;
