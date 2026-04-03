const scraperService = require('./src/services/scraperService');

async function testFixes() {
    const urls = [
        'https://www.amazon.com.tr/Lenovo-i5-13420H-1920x1200-Anti-glare-83K1004ETR/dp/B0F8J9JT9D',
        'https://www.vatanbilgisayar.com/lenovo-ideapad-slim-3-13-nesil-core-i7-13620h-16gb-512gb-ssd-15-3inc-w11.html'
    ];

    console.log('🧪 Amazon & Vatan Düzeltme Testleri Başlıyor...');
    
    for (const url of urls) {
        console.log(`\n🔍 Test ediliyor: ${url}`);
        try {
            const data = await scraperService.scrapeProduct(url);
            console.log('✅ Sonuç:');
            console.log(`   Başlık: ${data.title.substring(0, 50)}...`);
            console.log(`   Fiyat: ${data.price} TL`);
            console.log(`   Görsel: ${data.image}`);
        } catch (err) {
            console.error(`❌ Hata (${url}):`, err.message);
        }
    }
    process.exit(0);
}

testFixes();
