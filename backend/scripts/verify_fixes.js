const { connectDB } = require('../src/config/db');
const ScraperEngine = require('../src/services/scraper/ScraperEngine');
const ConfigService = require('../src/services/scraper/ConfigService');

async function verifyFixes() {
    let pool;
    try {
        console.log("🔍 Site düzenlemeleri doğrulanıyor...");
        pool = await connectDB();

        const testUrls = [
            { name: 'Itopya', url: 'https://www.itopya.com/msi-m100r-rgb-tempered-glass-usb-32-mid-tower-kasa_u23126' },
            { name: 'Teknosa', url: 'https://www.teknosa.com/apple-iphone-15-128gb-siyah-akilli-telefon-p-125078572' },
            { name: 'Amazon', url: 'https://www.amazon.com.tr/dp/B0CHXB8HHP' },
            { name: 'PttAVM', url: 'https://www.pttavm.com/nivea-men-tiras-jeli-hassas-200-ml-x-2-adet-p-423528859' },
            { name: 'Incehesap', url: 'https://www.incehesap.com/gamepower-warship-rgb-gaming-mouse-fiyati-45124/' },
            { name: 'Idefix', url: 'https://www.idefix.com/apple-iphone-15-128-gb-siyah-p-290074' },
            { name: 'MediaMarkt', url: 'https://www.mediamarkt.com.tr/tr/product/_apple-iphone-15-128-gb-akıllı-telefon-siyah-mtp03tu-a-1230896.html' },
            { name: 'Casper', url: 'https://www.casper.com.tr/laptop-oyun-bilgisayari/excalibur-g870' }
        ];

        for (const test of testUrls) {
            console.log(`\n🌐 Test Ediliyor: ${test.name}`);
            try {
                const config = await ConfigService.getConfig(test.url);
                if (!config) {
                    console.log(`❌ ${test.name} için konfigürasyon bulunamadı.`);
                    continue;
                }

                const data = await ScraperEngine.scrape(test.url, config);
                console.log(`✅ İsim: ${data.title?.substring(0, 50)}...`);
                console.log(`✅ Fiyat: ${data.priceText} TL`);
                console.log(`✅ Görsel: ${data.coverImage ? 'VAR' : 'YOK'} (${data.coverImage?.substring(0, 30)})`);
            } catch (err) {
                console.log(`❌ ${test.name} Hatası: ${err.message}`);
            }
        }

    } catch (err) {
        console.error("❌ Genel Hata:", err.message);
    } finally {
        if (pool) await pool.close();
        process.exit(0);
    }
}

verifyFixes();
