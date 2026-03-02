/**
 * Hepsiburada satıcı-spesifik fiyat debug
 * URL'de merchantId varsa o satıcının fiyatını bulmak
 * 
 * Kullanım: node hepsi_seller_debug.js [URL]
 * Örnek: node hepsi_seller_debug.js "https://www.hepsiburada.com/...?merchantId=12345"
 */
const puppeteer = require('puppeteer-extra');
const StealthPlugin = require('puppeteer-extra-plugin-stealth');
puppeteer.use(StealthPlugin());

// URL'den merchantId çıkar
const url = process.argv[2] || 'https://www.hepsiburada.com/hp-victus-gaming-15-fa2704nt-intel-core-i5-13420h-16gb-512gb-ssd-rtx3050-freedos-15-6-tasinabilir-bilgisayar-b7tg9ea-p-HBCV00008KY9FY';
const merchantId = new URL(url).searchParams.get('merchantId');

console.log('\n='.repeat(60));
console.log('🔍 Hepsiburada Satıcı Fiyat Debug');
console.log('URL:', url.substring(0, 90));
console.log('merchantId:', merchantId || '(YOK — varsayılan satıcı)');
console.log('='.repeat(60));

(async () => {
    const browser = await puppeteer.launch({
        headless: 'new',
        executablePath: '/bin/google-chrome-stable',
        args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-blink-features=AutomationControlled', '--disable-gpu', '--lang=tr-TR', '--window-size=1920,1080'],
    });
    try {
        const page = await browser.newPage();
        await page.evaluateOnNewDocument(() => {
            Object.defineProperty(navigator, 'webdriver', { get: () => false });
            window.chrome = { runtime: {} };
        });
        await page.setUserAgent('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/122.0.0.0 Safari/537.36');
        await page.setViewport({ width: 1920, height: 1080 });

        await page.goto(url, { waitUntil: 'networkidle2', timeout: 60000 });
        console.log('\n✅ Sayfa yüklendi — 8sn bekleniyor...');
        await new Promise(r => setTimeout(r, 8000));

        const result = await page.evaluate((merchantId) => {
            // 1. Tüm fiyat alanlarını bul (data-test-id ile)
            const priceContainers = [];
            document.querySelectorAll('[data-test-id*="price"]').forEach(el => {
                const t = el.innerText?.trim();
                if (t) priceContainers.push({
                    testId: el.getAttribute('data-test-id'),
                    cls: el.className?.substring(0, 80),
                    text: t.substring(0, 60),
                    html: el.outerHTML?.substring(0, 200),
                });
            });

            // 2. "Diğer Satıcılar" bölümünü bul
            const otherSellers = [];
            // Birden fazla satıcıyı listeleyen alanlar
            const sellerRows = document.querySelectorAll(
                '[data-test-id*="seller"], [class*="merchant"], [class*="seller"], [class*="Seller"], [class*="other-seller"]'
            );
            sellerRows.forEach(el => {
                const t = el.innerText?.trim().substring(0, 100);
                if (t) otherSellers.push({
                    testId: el.getAttribute('data-test-id'),
                    cls: el.className?.substring(0, 60),
                    text: t,
                });
            });

            // 3. merchantId içeren elementler
            const merchantEls = [];
            document.querySelectorAll('[data-merchant-id], [data-merchantid], [data-seller-id]').forEach(el => {
                merchantEls.push({
                    merchantId: el.getAttribute('data-merchant-id') || el.getAttribute('data-merchantid') || el.getAttribute('data-seller-id'),
                    cls: el.className?.substring(0, 60),
                    text: el.innerText?.trim().substring(0, 60),
                });
            });

            // 4. Tüm görünür fiyat elementleri (sıralı, TL içeren)
            const allPrices = [];
            document.querySelectorAll('*').forEach(el => {
                if (el.childElementCount > 0) return;
                const t = el.innerText?.trim();
                if (!t || t.length > 40 || !(t.includes('TL') || t.includes('₺'))) return;
                if (!t.match(/[\d.,]+/)) return;
                const s = window.getComputedStyle(el);
                if (s.display === 'none' || s.visibility === 'hidden') return;
                // Bu elementin atalarını kontrol et — satıcı ilgili mi?
                let ancestor = el.parentElement;
                const ancestorInfo = [];
                for (let i = 0; i < 5; i++) {
                    if (!ancestor) break;
                    const cls = ancestor.className?.substring(0, 50);
                    const testId = ancestor.getAttribute('data-test-id') || '';
                    const mId = ancestor.getAttribute('data-merchant-id') || ancestor.getAttribute('data-merchantid') || '';
                    ancestorInfo.push({ cls, testId, mId });
                    ancestor = ancestor.parentElement;
                }
                allPrices.push({
                    tag: el.tagName,
                    cls: el.className?.substring(0, 80),
                    id: el.id?.substring(0, 30),
                    text: t,
                    fs: s.fontSize,
                    lt: s.textDecoration.includes('line-through'),
                    ancestors: ancestorInfo,
                });
            });

            // 5. URL query parametresi - sayfa kaynağında merchantId geçiyor mu?
            const bodyHasMerchant = document.body.innerHTML.includes('merchantId');
            const bodyHasSellerId = document.body.innerHTML.includes('sellerId');

            return {
                priceContainers: priceContainers.slice(0, 15),
                otherSellers: otherSellers.slice(0, 10),
                merchantEls: merchantEls.slice(0, 10),
                allPrices: allPrices.slice(0, 25),
                bodyHasMerchant,
                bodyHasSellerId,
            };
        }, merchantId);

        console.log('\n📦 [data-test-id*="price"] elementleri:');
        result.priceContainers.forEach(p => console.log('  testId="' + p.testId + '" → "' + p.text.substring(0, 50) + '"'));

        console.log('\n🏪 Satıcı elementleri:');
        if (result.otherSellers.length === 0) console.log('  (Hiç bulunamadı)');
        result.otherSellers.forEach(s => console.log('  testId="' + s.testId + '" cls="' + s.cls + '" → "' + s.text + '"'));

        console.log('\n🔑 data-merchant-id elementleri:');
        if (result.merchantEls.length === 0) console.log('  (Hiç bulunamadı)');
        result.merchantEls.forEach(m => console.log('  merchantId=' + m.merchantId + ' cls="' + m.cls + '" → "' + m.text + '"'));

        console.log('\n💰 TÜM GÖRÜNÜR FİYATLAR:');
        result.allPrices.forEach(p => {
            const ancestors = p.ancestors.map(a => (a.testId || a.cls || '').substring(0, 30)).filter(Boolean).join(' > ');
            console.log('  <' + p.tag + ' [' + p.fs + '] cls="' + p.cls.substring(0, 50) + '" → "' + p.text + '"' + (p.lt ? ' STRIKETHROUGH' : ''));
            if (ancestors) console.log('    Atalar: ' + ancestors);
        });

        console.log('\n🔎 HTML\'de merchantId geçiyor mu:', result.bodyHasMerchant, '| sellerId:', result.bodyHasSellerId);

    } finally {
        await browser.close();
        process.exit(0);
    }
})();
