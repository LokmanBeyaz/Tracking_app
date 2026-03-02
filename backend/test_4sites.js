/**
 * 4 site scraper testi — gerçek ürün linkleriyle
 * Kullanım: node test_4sites.js [trendyol|hepsiburada|amazon|n11|all]
 */
const scraperService = require('./src/services/scraperService');

const TEST_URLS = {
    trendyol: 'https://www.trendyol.com/lenovo/ideapad-slim-3-14irh10-intel-i5-13420h-ddr5-16gb-512gb-freedos-14-inc-aydinlatmali-klavye-83k00027tr-p-922021626',
    hepsiburada: 'https://www.hepsiburada.com/hp-victus-gaming-15-fa2704nt-intel-core-i5-13420h-16gb-512gb-ssd-rtx3050-freedos-15-6-tasinabilir-bilgisayar-b7tg9ea-p-HBCV00008KY9FY',
    amazon: 'https://www.amazon.com.tr/Lenovo-IdeaPad-i7-13620H-Bilgisayar-83K10060TR/dp/B0FL7GZD6K',
    n11: 'https://www.n11.com/urun/lenovo-loq-15iax9-83gs00p8tr-i5-12600hx-16-gb-1-tb-ssd-6-gb-rtx3050-156-dos-dizustu-bilgisayar-69270020',
};

(async () => {
    const target = process.argv[2] || 'all';
    const sites = target === 'all' ? Object.keys(TEST_URLS) : [target];
    const results = [];

    for (const site of sites) {
        console.log('\n' + '='.repeat(60));
        console.log(`🌐 ${site.toUpperCase()} SCRAPER TESTİ`);
        console.log('='.repeat(60));
        console.log('URL:', TEST_URLS[site].substring(0, 80));
        try {
            const data = await scraperService.scrapeProduct(TEST_URLS[site], 2);
            const ok = data.price > 0;
            console.log('\n📊 SONUÇ:');
            console.log(`   Başlık : ${data.title.substring(0, 70)}`);
            console.log(`   Fiyat  : ${data.price > 0 ? data.price + ' TL' : '❌ bulunamadı'}`);
            console.log(`   Görsel : ${(data.images || []).length} adet`);
            console.log(`   Durum  : ${ok ? '✅ BAŞARILI' : '❌ BAŞARISIZ'}`);
            if (data.images && data.images[0]) console.log(`   İlk img: ${data.images[0].substring(0, 80)}`);
            results.push({ site, ok, price: data.price, images: (data.images || []).length });
        } catch (e) {
            console.error(`❌ Hata: ${e.message.substring(0, 100)}`);
            results.push({ site, ok: false, error: e.message.substring(0, 60) });
        }
    }

    if (sites.length > 1) {
        console.log('\n\n' + '='.repeat(60));
        console.log('📋 TOPLAM SONUÇ');
        console.log('='.repeat(60));
        results.forEach(r => {
            const icon = r.ok ? '✅' : '❌';
            const detail = r.ok ? `${r.price} TL | ${r.images} görsel` : (r.error || 'başarısız');
            console.log(`${icon} ${r.site.toUpperCase().padEnd(15)} ${detail}`);
        });
    }
    process.exit(0);
})();
