const scraperService = require('./src/services/scraperService');

async function testPTTAVMFix() {
    const url = 'https://www.pttavm.com/hp-victus-gaming-15-fa0011nt-intel-core-i5-12450h-16gb-512gb-ssd-4gb-rtx3050-freedos-15-6-fhd-tasinabilir-bilgisayar-80d33ea-p-1313442252';
    console.log('🧪 PTTAVM Fiyat Çekme Testi (v2) Başlıyor...');
    try {
        const data = await scraperService.scrapeProduct(url);
        console.log('✅ Scrape Başarılı!');
        console.log(`   Başlık: ${data.title}`);
        console.log(`   Fiyat: ${data.price} TL`);
        
        if (data.price === 42929.05) {
            console.log('💎 DOĞRU FİYAT: Ana ürün fiyatı (42929.05 TL) başarıyla çekildi.');
        } else if (data.price === 36948.44) {
            console.log('❌ HATALI FİYAT: Yanlış ürünün (Dell) fiyatı çekildi!');
        } else {
            console.log(`ℹ️ Fiyat Değişmiş Olabilir: ${data.price} TL`);
        }
    } catch (err) {
        console.error('❌ Scrape Hatası:', err.message);
    }
    process.exit(0);
}

testPTTAVMFix();
