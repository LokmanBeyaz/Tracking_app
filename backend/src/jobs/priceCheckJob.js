const cron = require('node-cron');
const { workerData, parentPort, isMainThread, Worker } = require('worker_threads');
const scraperService = require('../services/scraperService');
const productRepository = require('../repositories/productRepository');
const notificationService = require('../services/notificationService');
const logger = require('../utils/logger');

// =============================================
// WORKER THREAD MOD: Alt iş parçacığı mantığı
// =============================================
if (!isMainThread) {
    /**
     * Her worker thread, kendisine atanan ürün grubunu (chunk) scrape eder.
     * Ana thread ile parentPort üzerinden haberleşir.
     */
    (async () => {
        const products = workerData.products;

        for (const product of products) {
            try {
                // Random gecikme: Bot tespiti koruması
                await new Promise(r => setTimeout(r, Math.random() * 1200));

                logger.debug(`[Worker] Taranıyor: ${(product.ProductName || '').substring(0, 25)}...`);
                const newData = await scraperService.scrapeProduct(product.ProductURL);

                if (!newData || newData.price === 0) {
                    logger.warn(`[Worker] Fiyat çekilemedi (skip): ID:${product.ProductID}`);
                    parentPort.postMessage({ type: 'skip', productId: product.ProductID });
                    continue;
                }

                const oldPrice = Number(product.CurrentPrice || 0);
                const newPrice = Number(newData.price);

                // ================================
                // Fiyat Sapma Koruması
                // Ani %90+ düşüş → hatalı fiyat, atla
                // ================================
                if (oldPrice > 0 && newPrice < oldPrice * 0.10) {
                    logger.warn(`[Worker] ⚠️ Sapma koruması devreye girdi! ID:${product.ProductID} | ${oldPrice} → ${newPrice}`);
                    parentPort.postMessage({ type: 'anomaly', productId: product.ProductID, oldPrice, newPrice });
                    continue;
                }

                // SP aracılığıyla güncelle (fiyat geçmişi + bildirim DB'de işlenir)
                await productRepository.updatePrice(product.ProductID, {
                    price: newPrice,
                    name: newData.title,
                    image: newData.image,
                    seller: newData.seller,
                    images: newData.images,
                    stock: 'InStock',
                });

                // Stok değişimi: OutOfStock → InStock bildir
                if (product.StockStatus && product.StockStatus !== 'InStock') {
                    await notificationService.sendBackInStockNotification(product.ProductID, newData.title || product.ProductName);
                }

                // FCM push: Fiyat düştüyse gönder
                if (newPrice < oldPrice) {
                    await notificationService.sendPriceDropNotification(
                        product.ProductID,
                        newData.title || product.ProductName,
                        oldPrice,
                        newPrice,
                        0 // Her takipçinin kendi targetPrice'ı SP'de kontrol edilir
                    );
                }

                const changed = Math.abs(oldPrice - newPrice) > 0.01;
                parentPort.postMessage({
                    type: changed ? 'updated' : 'noChange',
                    productId: product.ProductID,
                    oldPrice,
                    newPrice,
                });

            } catch (err) {
                logger.error(`[Worker] Ürün tarama hatası ID:${product.ProductID}`, { error: err.message });
                parentPort.postMessage({ type: 'error', productId: product.ProductID, error: err.message });
            }
        }

        parentPort.postMessage({ type: 'done' });
    })();
}

// =============================================
// ANA THREAD MOD: Job koordinatörü
// =============================================

/**
 * Ürün listesini chunk'lara böler ve her chunk için bir Worker Thread başlatır.
 * Bu sayede thread başına max CHUNK_SIZE ürün işlenir, sistem asılı kalmaz.
 */
const checkPrices = async () => {
    logger.info('⏰ Fiyat kontrol döngüsü başladı...');

    try {
        const products = await productRepository.findAllForTracking();

        if (products.length === 0) {
            logger.warn('⚠️ Takip edilen ürün yok.');
            return;
        }

        const CHUNK_SIZE = 3;
        const chunks = [];
        for (let i = 0; i < products.length; i += CHUNK_SIZE) {
            chunks.push(products.slice(i, i + CHUNK_SIZE));
        }

        logger.info(`📦 ${products.length} ürün, ${chunks.length} chunk'a bölündü.`);

        // Her chunk'ı sırayla bir Worker Thread'de çalıştır
        for (let i = 0; i < chunks.length; i++) {
            await new Promise((resolve, reject) => {
                const worker = new Worker(__filename, { workerData: { products: chunks[i] } });

                logger.info(`📦 Chunk ${i + 1}/${chunks.length} başlatıldı (${chunks[i].length} ürün)`);

                worker.on('message', (msg) => {
                    switch (msg.type) {
                        case 'updated':
                            logger.info(`💰 Fiyat değişti: ID:${msg.productId} | ${msg.oldPrice} → ${msg.newPrice}`);
                            break;
                        case 'noChange':
                            logger.debug(`💤 Değişiklik yok: ID:${msg.productId}`);
                            break;
                        case 'skip':
                            logger.warn(`❌ Atlanan (fiyat çekilemedi): ID:${msg.productId}`);
                            break;
                        case 'anomaly':
                            logger.warn(`🚨 Sapma koruması! ID:${msg.productId} | ${msg.oldPrice} → ${msg.newPrice}`);
                            break;
                        case 'error':
                            logger.error(`❌ Worker hatası ID:${msg.productId}`, { error: msg.error });
                            break;
                        case 'done':
                            break;
                    }
                });

                worker.on('error', reject);
                worker.on('exit', (code) => {
                    if (code !== 0) reject(new Error(`Worker exited with code ${code}`));
                    else resolve();
                });
            });

            // Chunk'lar arası kısa bekleme
            if (i < chunks.length - 1) {
                await new Promise(r => setTimeout(r, 3000));
            }
        }

        logger.info('✅ Fiyat kontrol döngüsü tamamlandı.');

    } catch (err) {
        logger.error('❌ Cron Job Hatası:', { error: err.message });
    }
};

const startCronJob = () => {
    // Her 5 dakikada bir çalış
    cron.schedule('*/5 * * * *', checkPrices);
    logger.info('⏳ Otomatik fiyat takip servisi başlatıldı (Her 5 dakikada bir çalışıyor).');
};

module.exports = { startCronJob, checkPrices };