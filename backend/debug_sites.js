/**
 * 4 site için DOM Inspector
 * Kullanım: node debug_sites.js [trendyol|hepsiburada|amazon|n11|all]
 */
const puppeteer = require('puppeteer-extra');
const StealthPlugin = require('puppeteer-extra-plugin-stealth');
puppeteer.use(StealthPlugin());

// ─── TEST URL'LERİ — geçerli ürün linkleri ───────────────────
const URLS = {
    trendyol: 'https://www.trendyol.com/lenovo/ideapad-slim-3-14irh10-intel-i5-13420h-ddr5-16gb-512gb-freedos-14-inc-aydinlatmali-klavye-83k00027tr-p-922021626',
    hepsiburada: 'https://www.hepsiburada.com/hp-victus-gaming-15-fa2704nt-intel-core-i5-13420h-16gb-512gb-ssd-rtx3050-freedos-15-6-tasinabilir-bilgisayar-b7tg9ea-p-HBCV00008KY9FY',
    amazon: 'https://www.amazon.com.tr/Lenovo-IdeaPad-i7-13620H-Bilgisayar-83K10060TR/dp/B0FL7GZD6K',
    n11: 'https://www.n11.com/urun/lenovo-loq-15iax9-83gs00p8tr-i5-12600hx-16-gb-1-tb-ssd-6-gb-rtx3050-156-dos-dizustu-bilgisayar-69270020',
};

const WAIT_TIMES = { trendyol: 9000, hepsiburada: 9000, amazon: 7000, n11: 12000 };
const WAIT_UNTIL = { trendyol: 'networkidle2', hepsiburada: 'networkidle2', amazon: 'domcontentloaded', n11: 'networkidle2' };

const UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36';

async function inspect(site) {
    const url = URLS[site];
    console.log(`\n${'='.repeat(60)}`);
    console.log(`🔍 ${site.toUpperCase()} — ${url.substring(0, 70)}`);
    console.log('='.repeat(60));

    let browser;
    try {
        browser = await puppeteer.launch({
            headless: 'new',
            executablePath: '/bin/google-chrome-stable',
            args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-blink-features=AutomationControlled', '--disable-gpu', '--lang=tr-TR', '--window-size=1920,1080'],
        });
        const page = await browser.newPage();
        await page.evaluateOnNewDocument(() => {
            Object.defineProperty(navigator, 'webdriver', { get: () => false });
            window.chrome = { runtime: {}, loadTimes: () => { }, csi: () => { }, app: {} };
        });
        await page.setUserAgent(UA);
        await page.setViewport({ width: 1920, height: 1080 });

        const waitMs = WAIT_TIMES[site] || 7000;
        await page.goto(url, { waitUntil: WAIT_UNTIL[site] || 'domcontentloaded', timeout: 60000 });
        console.log(`✅ Sayfa yüklendi — ${waitMs / 1000}sn bekleniyor...`);
        await new Promise(r => setTimeout(r, waitMs));

        // Scroll (lazy load tetikle)
        await page.evaluate(async () => {
            for (let i = 0; i < 6; i++) { window.scrollBy(0, 500); await new Promise(r => setTimeout(r, 200)); }
            window.scrollTo(0, 0);
        });
        await new Promise(r => setTimeout(r, 1000));

        const r = await page.evaluate(() => {
            // H1'ler
            const h1s = Array.from(document.querySelectorAll('h1')).map(e => ({
                cls: e.className.substring(0, 60), id: e.id, text: e.innerText?.trim().substring(0, 80)
            }));

            // Fiyat elementleri (yaprak + görünür + TL/₺ içeren)
            const prices = [];
            const all = document.querySelectorAll('*');
            for (const el of all) {
                if (el.childElementCount > 0) continue;
                const t = el.innerText?.trim();
                if (!t || t.length > 35 || !(t.includes('TL') || t.includes('₺'))) continue;
                if (!t.match(/[\d.,]+/)) continue;
                const s = window.getComputedStyle(el);
                if (s.display === 'none' || s.visibility === 'hidden' || s.opacity === '0') continue;
                prices.push({
                    tag: el.tagName,
                    cls: el.className?.substring(0, 80),
                    id: el.id?.substring(0, 30),
                    text: t,
                    lt: s.textDecoration.includes('line-through'),
                    fs: s.fontSize,
                });
            }

            // Görseller (200px+)
            const imgs = Array.from(document.querySelectorAll('img'))
                .filter(i => (i.naturalWidth || i.width) > 200)
                .slice(0, 6)
                .map(i => ({
                    cls: i.className?.substring(0, 70), id: i.id,
                    src: (i.getAttribute('data-src') || i.getAttribute('data-lazy-src') || i.getAttribute('data-original') || i.src || '').substring(0, 110),
                    w: i.naturalWidth || i.width, h: i.naturalHeight || i.height,
                }));

            // JSON-LD
            const lds = [];
            document.querySelectorAll('script[type="application/ld+json"]').forEach(s => {
                try {
                    const o = JSON.parse(s.textContent);
                    if (o['@type'] === 'Product' || o.offers)
                        lds.push({ name: o.name?.substring(0, 60), price: o.offers?.price || o.offers?.lowPrice, image: (Array.isArray(o.image) ? o.image[0] : o.image)?.substring(0, 80) });
                } catch (_) { }
            });

            // window.model (N11)
            let wm = null;
            if (typeof window.model !== 'undefined') {
                try { wm = { price: window.model.product?.price, title: window.model.product?.name?.substring(0, 60) }; } catch (_) { }
            }

            return { title: document.title.substring(0, 80), h1s, prices: prices.slice(0, 20), imgs, lds, wm };
        });

        console.log('📄 Başlık:', r.title);
        console.log('\n� H1\'ler:');
        r.h1s.forEach(h => console.log(`   class="${h.cls}" id="${h.id}" → "${h.text}"`));

        console.log('\n💰 FİYAT ELEMENTLERİ (görünür):');
        if (r.prices.length === 0) console.log('   ⚠️ Hiç bulunamadı!');
        r.prices.forEach(p => {
            const flags = p.lt ? ' ⚠️ÜSTÜ-ÇİZİLİ' : '';
            console.log(`   <${p.tag} class="${p.cls.substring(0, 50)}" id="${p.id}"> [${p.fs}] → "${p.text}"${flags}`);
        });

        if (r.lds.length > 0) {
            console.log('\n� JSON-LD:');
            r.lds.forEach(l => console.log(`   price=${l.price} | name="${l.name}"`));
        }

        if (r.wm) console.log('\n🪟 window.model:', JSON.stringify(r.wm));

        console.log('\n🖼️  GÖRSELLER (200px+):');
        if (r.imgs.length === 0) console.log('   ⚠️ Hiç bulunamadı!');
        r.imgs.forEach(i => console.log(`   ${i.w}x${i.h} | class="${i.cls}" id="${i.id}" | ${i.src}`));

    } catch (e) {
        console.error('❌ HATA:', e.message.substring(0, 300));
    } finally {
        if (browser) await browser.close();
    }
}

(async () => {
    const target = process.argv[2] || 'all';
    const sites = target === 'all' ? Object.keys(URLS) : [target];
    for (const site of sites) await inspect(site);
    process.exit(0);
})();
