const scraperService = require('./src/services/scraperService');

async function testPTTAVM() {
    const url = 'https://www.pttavm.com/hp-victus-gaming-15-fa0011nt-intel-core-i5-12450h-16gb-512gb-ssd-4gb-rtx3050-freedos-15-6-fhd-tasinabilir-bilgisayar-80d33ea-p-1313442252';
    console.log('🧪 PTTAVM Scrape Testi Başlıyor...');
    try {
        const data = await scraperService.scrapeProduct(url);
        console.log('✅ Scrape Başarılı!');
        console.log(JSON.stringify(data, null, 2));
    } catch (err) {
        console.error('❌ Scrape Hatası:', err.message);
    }
    process.exit(0);
}

testPTTAVM();
