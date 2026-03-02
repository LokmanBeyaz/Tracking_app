const puppeteer = require('puppeteer-extra');
const StealthPlugin = require('puppeteer-extra-plugin-stealth');

puppeteer.use(StealthPlugin());

// --- Rastgele User-Agent Havuzu ---
const USER_AGENTS = [
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/121.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:123.0) Gecko/20100101 Firefox/123.0',
];

// Atlanacak görsel URL parçaları
const BLOCKED_IMAGE_PATTERNS = [
    'logo', 'banner', 'icon', 'avatar', 'placeholder', 'loading', 'spinner',
    'sprite', 'flag', 'badge', 'advertisement', 'advert', 'captcha', 'pixel',
    'tracking', 'analytics', 'campaign', 'promo', '1x1', '2x2', 'spacer', 'blank',
    '404', 'error',
    // N11 logo / marka görselleri
    'n11-logo', 'prd-logo', '/logo/', 'site-logo', 'brand-logo',
    // Hepsiburada servis görselleri
    'cargo-logo', 'microsoft_365', 'koruma_paketi', 'hb-banner',
    // Genel servis/kargo logo'ları
    'cargo', 'shipping', 'payment', 'mastercard', 'visa', 'troy',
];

function detectSite(url) {
    if (url.includes('trendyol.com')) return 'trendyol';
    if (url.includes('hepsiburada.com')) return 'hepsiburada';
    if (url.includes('n11.com')) return 'n11';
    if (url.includes('amazon.com.tr') || url.includes('amazon.com')) return 'amazon';
    return 'generic';
}

// ─────────────────────────────────────────────────────────────
// Site konfigürasyonları — DOM analizine göre güncellenmiştir
// ─────────────────────────────────────────────────────────────
const SITE_CONFIGS = {

    // ── TRENDYOL ──────────────────────────────────────────────
    // Analiz 2025-03: span.discounted = ana fiyat, p.promotion-products-current-price = promo kutu fiyatı (YANLIŞ)
    trendyol: {
        priceSelectors: [
            'span.discounted',                      // ✅ Ana ürün indirimli fiyatı (27.899 TL gibi)
            '.product-price .discounted',
            '[class*="product-price"] span.discounted',
            'span[class*="prc"]',
            'span.prc-dsc',
            '.prc-dsc',
            // Aşağıdakiler fallback — promo kutusu fiyatlarını da çekebilir, dikkatli
            'p.new-price',
        ],
        skipPriceSelectors: [
            'p.promotion-products-current-price',   // Promo/kampanya kutusu — yanlış fiyat
            'p.promotion-products-old-price',
            '.prc-org', '.original-price',
            '[class*="old-price"]',
            '.old-price',
            // Ek servisler (sigorta, aksesuar vb.)
            '.vas-item-price-info',
        ],
        titleSelectors: [
            'h1.product-title',
            'h1[class*="product-title"]',
            'h1.pr-new-br span',
            'h1.pr-new-br',
            'h1',
        ],
        imageSelectors: [
            '._carouselImage_abb7111',              // 2025 class
            '.gallery-container img.detail-section-img',
            '.product-slide img',
            '[class*="carouselImage"]',
            '[class*="detail-section-img"]',
        ],
        gallerySelectors: [
            '._carouselImage_abb7111',
            '.gallery-container img.detail-section-img',
            '.product-slide img',
            '[class*="carouselImage"]',
        ],
        waitFor: 'h1, .prc-dsc, p[class*="current-price"]',
        waitUntil: 'networkidle2',
        timeout: 45000,
        extraWait: 8000,
        useJsonLd: false,
    },

    // ── HEPSİBURADA ───────────────────────────────────────────
    // Analiz 2025-03: H1 class obfuscated, fiyat ilk büyük SPAN, başka satıcı VP2hHKToKol3JB2hWyW5 class'ında
    hepsiburada: {
        priceSelectors: [
            '[data-test-id="default-price"]',       // Seçili/aktif satıcının fiyat konteyneri
            '[data-test-id="price"]',               // Seçili satıcı ana fiyari
            '[data-test-id="price-current-price"]', // Fallback
            '#offering-price',
            '[id*="offering-price"]',
        ],
        skipPriceSelectors: [
            '[data-test-id="price-old-price"]',
            '.original-price', '.oldPrice',
            '[class*="old-price"]',
            '[class*="original"]',
            // Diğer satıcılar kutusu fiyatları — atlanacak
            '.VP2hHKToKol3JB2hWyW5',
            '[class*="OtherSeller"]',
            '[class*="seller-price"]',
            '[class*="otherSeller"]',
        ],
        titleSelectors: [
            // Hepsiburada H1 class'ı sürekli değişiyor, class'sız seçim daha güvenilir
            'h1',
        ],
        imageSelectors: [
            'img[data-test-id="product-image-0"]',  // Stabil data-test-id
            'img.i9jTSpEeoI29_M1mOKct',             // 2025 ana ürün görseli class
            '[class*="hb-HbImage-view__image"]',
            '#productImageItem img',
            '.product-image img',
        ],
        gallerySelectors: [
            'img[data-test-id*="product-image"]',
            '[class*="hb-HbImage-view__image"]',
            '.product-images img',
        ],
        waitFor: '[data-test-id="price-current-price"], h1',
        waitUntil: 'networkidle2',
        timeout: 45000,
        extraWait: 8000,
        useJsonLd: false,
    },

    // ── N11 ───────────────────────────────────────────────────
    // Analiz 2025-03: h1.title.max-three-lines / ins (ana fiyat, 28px) / JSON-LD / window.model.product.images[].path
    // ÖNEMLİ: Görseller window.model üzerinden alınmalı (DOM'daki img'ler logo olabiliyor)
    n11: {
        priceSelectors: [
            'ins',                                  // Ana satış fiyatı — en büyük font
            '[class*="sale-price"]',
            '[class*="salePrice"]',
            '.discounted-price',
            '.newPrice ins',
        ],
        skipPriceSelectors: [
            '.priceBefore', '.oldPrice',
            '[class*="old-price"]',
            'del', 's',
            // Diğer satıcıların fiyat kartları
            '.product-card__detail-prices-price',
            '.product-card__detail-prices-old-price',
            '[class*="product-card"]',
        ],
        titleSelectors: [
            'h1.title',
            'h1[class*="title"]',
            'h1.product-name',
            'h1',
        ],
        imageSelectors: [
            // N11'de DOM görselleri logo olabiliyor — window.model öncelikli (useWindowModel:true)
            '.product-pictures img',
            '.product-photo-sub img',
            '.product-slide img',
            '[class*="product-picture"] img',
            '[class*="product-image"] img',
        ],
        gallerySelectors: [
            '.product-pictures img',
            '.product-photo-sub img',
            '.product-slide img',
            '[class*="product-picture"] img',
        ],
        waitFor: null,
        waitUntil: 'networkidle2',
        timeout: 60000,
        extraWait: 10000,
        useJsonLd: true,    // N11 JSON-LD güvenilir fiyat içeriyor
        useWindowModel: true, // window.model.product.price fallback
    },

    // ── AMAZON ────────────────────────────────────────────────
    // Analiz: h1#title / #corePriceDisplay_desktop_feature_div .a-offscreen / #landingImage
    amazon: {
        priceSelectors: [
            '#corePriceDisplay_desktop_feature_div .a-offscreen',
            '#corePriceDisplay_desktop_feature_div .a-price-whole',
            '#corePrice_feature_div .a-offscreen',
            '#corePrice_feature_div .a-price-whole',
            '#price_inside_buybox',
            '#priceblock_ourprice',
            '.a-price .a-offscreen',
        ],
        skipPriceSelectors: [
            '#priceblock_was_price',
            '.a-text-strike',
            '#listPriceValue',
        ],
        titleSelectors: [
            'h1#title span',
            '#productTitle',
            'h1[id="title"]',
            'h1',
        ],
        imageSelectors: [
            '#landingImage',
            '#imgBlkFront',
            '.a-dynamic-image[id="landingImage"]',
            '.selected-image img',
        ],
        gallerySelectors: [
            '#altImages .a-button-thumbnail img',
            '#imageBlock img[data-old-hires]',
            '#imageBlockThumbs img',
        ],
        waitFor: '#productTitle, #title, .a-price',
        waitUntil: 'domcontentloaded',
        timeout: 40000,
        extraWait: 6000,
        useJsonLd: true,    // Amazon da JSON-LD destekliyor
    },

    generic: {
        priceSelectors: [
            '[data-test-id="price-current-price"]',
            '.product-price', '.prc-dsc', '.price',
            'span[class*="price"]', '[itemprop="price"]',
        ],
        skipPriceSelectors: [],
        titleSelectors: ['h1', '[itemprop="name"]', '.product-name'],
        imageSelectors: ['[itemprop="image"]', '.product-image img'],
        gallerySelectors: [],
        waitFor: 'h1',
        waitUntil: 'domcontentloaded',
        timeout: 30000,
        extraWait: 4000,
        useJsonLd: true,
    },
};

class ScraperService {
    constructor() {
        this.browserOptions = {
            headless: 'new',
            executablePath: '/bin/google-chrome-stable',
            args: [
                '--no-sandbox',
                '--disable-setuid-sandbox',
                '--window-size=1920,1080',
                '--disable-blink-features=AutomationControlled',
                '--disable-features=IsolateOrigins,site-per-process',
                '--disable-web-security',
                '--lang=tr-TR,tr',
                '--disable-infobars',
                '--disable-dev-shm-usage',
                '--ignore-certificate-errors',
                '--disable-accelerated-2d-canvas',
                '--disable-gpu',
            ],
        };
    }

    _randomUA() {
        return USER_AGENTS[Math.floor(Math.random() * USER_AGENTS.length)];
    }

    _sleep(ms) {
        return new Promise(r => setTimeout(r, ms));
    }

    async scrapeProduct(url, retries = 3) {
        for (let attempt = 1; attempt <= retries; attempt++) {
            console.log(`🔄 Deneme ${attempt}/${retries}: ${url.substring(0, 70)}...`);
            try {
                const result = await this._scrapeOnce(url);
                if (result && result.price > 0) {
                    console.log(`✅ Başarılı! Fiyat: ${result.price} TL — "${result.title.substring(0, 40)}"`);
                    return result;
                }
                console.log(`⚠️ Deneme ${attempt}: Fiyat bulunamadı.`);
            } catch (err) {
                console.error(`❌ Deneme ${attempt} hata:`, err.message.substring(0, 150));
            }
            if (attempt < retries) {
                const wait = attempt * 5000;
                console.log(`⏳ ${wait / 1000}sn bekleniyor...`);
                await this._sleep(wait);
            }
        }
        console.error(`❌ ${retries} denemede de başarısız: ${url.substring(0, 70)}`);
        return { title: 'Hata', image: '', images: [], price: 0 };
    }

    async _scrapeOnce(url) {
        let browser;
        const siteType = detectSite(url);
        const config = SITE_CONFIGS[siteType];
        console.log(`🌐 Site: ${siteType}`);

        try {
            browser = await puppeteer.launch(this.browserOptions);
            const page = await browser.newPage();

            // Bot tespitini engelle
            await page.evaluateOnNewDocument(() => {
                Object.defineProperty(navigator, 'webdriver', { get: () => false });
                Object.defineProperty(navigator, 'languages', { get: () => ['tr-TR', 'tr', 'en-US', 'en'] });
                Object.defineProperty(navigator, 'platform', { get: () => 'Win32' });
                Object.defineProperty(navigator, 'plugins', {
                    get: () => [1, 2, 3, 4, 5].map(i => ({
                        name: `Shockwave Flash ${i}`,
                        filename: `flash${i}.dll`,
                        description: `Plugin ${i}`,
                    })),
                });
                window.chrome = {
                    runtime: {},
                    loadTimes: () => { },
                    csi: () => { },
                    app: {},
                };
                Object.defineProperty(screen, 'width', { get: () => 1920 });
                Object.defineProperty(screen, 'height', { get: () => 1080 });
            });

            await page.setUserAgent(this._randomUA());
            await page.setViewport({ width: 1920, height: 1080 });
            await page.setExtraHTTPHeaders({
                'Accept-Language': 'tr-TR,tr;q=0.9,en-US;q=0.8,en;q=0.7',
                'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8',
                'Accept-Encoding': 'gzip, deflate, br',
                'Cache-Control': 'max-age=0',
                'Upgrade-Insecure-Requests': '1',
                'sec-ch-ua': '"Chromium";v="122", "Not(A:Brand";v="24", "Google Chrome";v="122"',
                'sec-ch-ua-mobile': '?0',
                'sec-ch-ua-platform': '"Windows"',
                'Sec-Fetch-Dest': 'document',
                'Sec-Fetch-Mode': 'navigate',
                'Sec-Fetch-Site': 'none',
                'Sec-Fetch-User': '?1',
            });

            // N11 Cloudflare bypass: önce ana sayfaya git, cookie al, sonra ürün sayfasına geç
            if (siteType === 'n11') {
                console.log('🛡️  N11: Cloudflare bypass — ana sayfa ziyaret ediliyor...');
                try {
                    await page.goto('https://www.n11.com/', { waitUntil: 'domcontentloaded', timeout: 30000 });
                    await this._sleep(4000);
                    // Arama yaparak Cloudflare challenge'ı geç
                    await page.setExtraHTTPHeaders({
                        'Referer': 'https://www.n11.com/',
                        'Sec-Fetch-Site': 'same-origin',
                    });
                } catch (_) {
                    console.log('⚠️  N11 ana sayfa yüklenemedi, direkt devam...');
                }
            }

            await page.goto(url, {
                waitUntil: config.waitUntil,
                timeout: config.timeout,
            });

            if (config.waitFor) {
                try {
                    await page.waitForSelector(config.waitFor, { timeout: 12000 });
                } catch (_) {
                    console.log(`⚠️ Selector beklenemedi, devam ediliyor...`);
                }
            }

            await this._sleep(config.extraWait);
            await this._autoScroll(page);
            await this._sleep(1500);

            // ─── Sayfa verisini topla ───
            const data = await page.evaluate((cfg, blockedPatterns, siteType) => {
                // ── Yardımcı: en iyi img src ──
                function getBestSrc(el) {
                    return el.getAttribute('data-src') ||
                        el.getAttribute('data-lazy-src') ||
                        el.getAttribute('data-original') ||
                        el.getAttribute('data-zoom-image') ||
                        el.getAttribute('data-zoom-src') ||
                        el.getAttribute('src') || '';
                }

                function isProductImage(src) {
                    if (!src || !src.startsWith('http')) return false;
                    const lower = src.toLowerCase();
                    return !blockedPatterns.some(p => lower.includes(p));
                }

                // ── JSON-LD'den veri ──
                let jsonLdPrice = null;
                let jsonLdTitle = null;
                let jsonLdImage = null;
                if (cfg.useJsonLd) {
                    document.querySelectorAll('script[type="application/ld+json"]').forEach(s => {
                        try {
                            const o = JSON.parse(s.textContent);
                            if ((o['@type'] === 'Product' || o.offers) && !jsonLdPrice) {
                                const p = o.offers && (o.offers.price || o.offers.lowPrice);
                                if (p && String(p).match(/[\d.,]+/)) jsonLdPrice = String(p);
                                if (o.name) jsonLdTitle = o.name;
                                if (o.image) jsonLdImage = Array.isArray(o.image) ? o.image[0] : o.image;
                            }
                        } catch (_) { }
                    });
                }

                // ── N11 window.model fallback ──
                let windowModelPrice = null;
                let windowModelImages = [];
                if (cfg.useWindowModel && typeof window.model !== 'undefined') {
                    try {
                        const prod = window.model.product;
                        if (prod) {
                            windowModelPrice = prod.price || prod.displayPrice || null;
                            if (Array.isArray(prod.images)) {
                                windowModelImages = prod.images
                                    .map(i => typeof i === 'string' ? i : i.path || '')
                                    .filter(Boolean)
                                    .map(p => p.replace('{0}', '800').replace('{size}', '800'));
                            }
                        }
                    } catch (_) { }
                }

                // ── FİYAT ──
                const skipTexts = new Set();
                (cfg.skipPriceSelectors || []).forEach(sel => {
                    document.querySelectorAll(sel).forEach(el => {
                        if (el.innerText) skipTexts.add(el.innerText.trim());
                    });
                });

                let priceText = '';
                for (const sel of cfg.priceSelectors) {
                    const elements = document.querySelectorAll(sel);
                    for (const el of elements) {
                        const txt = el.innerText?.trim() || el.textContent?.trim() || el.getAttribute('content') || '';
                        if (txt && !skipTexts.has(txt) && txt.match(/[\d.,]+/)) {
                            const style = window.getComputedStyle(el);
                            if (style.display === 'none' || style.visibility === 'hidden') continue;
                            priceText = txt;
                            break;
                        }
                    }
                    if (priceText) break;
                }

                // JSON-LD price fallback
                if (!priceText && jsonLdPrice) {
                    priceText = jsonLdPrice;
                }

                // window.model fallback (N11)
                if (!priceText && windowModelPrice) {
                    priceText = String(windowModelPrice);
                }

                // Genel fallback: görünür TL içeren elementler
                if (!priceText) {
                    const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
                    let node;
                    while (node = walker.nextNode()) {
                        const text = node.textContent.trim();
                        const parent = node.parentElement;
                        if (!parent) continue;
                        const style = window.getComputedStyle(parent);
                        if (style.textDecoration.includes('line-through')) continue;
                        if (style.display === 'none' || style.visibility === 'hidden') continue;
                        if (text.match(/^[\d.]+,\d{2}\s*(TL|₺)$/) && !skipTexts.has(text)) {
                            priceText = text;
                            break;
                        }
                    }
                }

                // ── BAŞLIK ──
                let title = '';
                for (const sel of cfg.titleSelectors) {
                    const el = document.querySelector(sel);
                    if (el && el.innerText?.trim()) {
                        title = el.innerText.trim();
                        break;
                    }
                }
                if (!title && jsonLdTitle) title = jsonLdTitle;
                if (!title) title = document.title.split('|')[0].split('-')[0].trim();

                // ── KAPAK RESMİ ──
                let coverImage = '';

                // N11 için window.model görselleri her zaman önce — DOM'daki resimler logo olabiliyor
                if (windowModelImages.length > 0) {
                    const first = windowModelImages.find(s => isProductImage(s));
                    if (first) coverImage = first;
                }

                // DOM selector'lardan kapak resmi (window.model yoksa veya boşsa)
                if (!coverImage) {
                    for (const sel of cfg.imageSelectors) {
                        const el = document.querySelector(sel);
                        if (el) {
                            const src = getBestSrc(el);
                            // Minimum boyut filtresi — logo/ikon boyutlarını (< 300px) at
                            const w = el.naturalWidth || el.width;
                            if (isProductImage(src) && w >= 300) {
                                coverImage = src;
                                break;
                            }
                        }
                    }
                }

                // JSON-LD image fallback
                if (!coverImage && jsonLdImage && isProductImage(jsonLdImage)) {
                    coverImage = jsonLdImage;
                }
                // Büyük img fallback — minimum 400px
                if (!coverImage) {
                    const allImgs = Array.from(document.querySelectorAll('img'));
                    const found = allImgs.find(img => {
                        const src = getBestSrc(img);
                        const w = img.naturalWidth || img.width;
                        return isProductImage(src) && w >= 400;
                    });
                    if (found) coverImage = getBestSrc(found);
                }

                // ── GALERİ ──
                const gallerySet = new Set();

                // N11 window.model görselleri — her zaman önce
                windowModelImages.forEach(src => {
                    if (isProductImage(src)) gallerySet.add(src);
                });

                if (coverImage) gallerySet.add(coverImage);

                for (const sel of (cfg.gallerySelectors || [])) {
                    document.querySelectorAll(sel).forEach(el => {
                        const src = getBestSrc(el).split('?')[0];
                        // Minimum 300px — logo/ikonları at
                        const w = el.naturalWidth || el.width;
                        if (src && isProductImage(src) && w >= 300) gallerySet.add(src);
                    });
                }

                if (gallerySet.size < 2) {
                    Array.from(document.querySelectorAll('img'))
                        .filter(img => {
                            const s = getBestSrc(img);
                            const w = img.naturalWidth || img.width;
                            return isProductImage(s) && w >= 400;
                        })
                        .slice(0, 8)
                        .forEach(img => gallerySet.add(getBestSrc(img).split('?')[0]));
                }

                return {
                    priceText,
                    title,
                    coverImage,
                    images: Array.from(gallerySet).filter(Boolean).slice(0, 8),
                };
            }, {
                priceSelectors: config.priceSelectors,
                skipPriceSelectors: config.skipPriceSelectors || [],
                titleSelectors: config.titleSelectors,
                imageSelectors: config.imageSelectors,
                gallerySelectors: config.gallerySelectors || [],
                useJsonLd: config.useJsonLd || false,
                useWindowModel: config.useWindowModel || false,
            }, BLOCKED_IMAGE_PATTERNS, siteType);

            const finalPrice = this._parsePrice(data.priceText);
            console.log(`💰 Ham fiyat: "${data.priceText}" → ${finalPrice} TL`);
            console.log(`🖼️  Galeri: ${data.images.length} görsel`);
            console.log(`📝 Başlık: "${(data.title || '').substring(0, 60)}"`);

            return {
                title: (data.title || 'İsimsiz Ürün').substring(0, 200),
                image: data.coverImage || (data.images[0] || ''),
                images: data.images,
                price: finalPrice,
            };

        } finally {
            if (browser) await browser.close();
        }
    }

    _parsePrice(rawText) {
        if (!rawText) return 0;

        // Tüm whitespace ve satır sonlarını temizle, boşluklarla birleştir
        const text = rawText.replace(/[\n\r\t]/g, ' ').replace(/\s+/g, ' ').trim();

        // 1) JSON-LD'den gelen tam sayı: "23362" veya "23362.5"
        if (/^\d+(\.\d+)?$/.test(text.replace(/\s/g, ''))) {
            const val = parseFloat(text);
            return !isNaN(val) && val > 0 ? Math.round(val * 100) / 100 : 0;
        }

        // 2) TR formatı tam (binlik nokta + ondalık virgül): "25.000,50 TL" → 25000.50
        const trFull = text.match(/([\d]{1,3}(?:\.[\d]{3})+,[\d]{1,2})/);
        if (trFull) {
            const val = parseFloat(trFull[1].replace(/\./g, '').replace(',', '.'));
            if (!isNaN(val) && val > 0) return val;
        }

        // 3) Sadece virgüllü ondalık (binlik nokta yok): "999,90 TL" → 999.90
        const trDecOnly = text.match(/\b([\d]+),([\d]{1,2})\b/);
        if (trDecOnly) {
            const val = parseFloat(trDecOnly[1] + '.' + trDecOnly[2]);
            if (!isNaN(val) && val > 0) return val;
        }

        // 4) Binlik noktaları olan tam sayı: "31.999 TL" → 31999
        //    (ondalık yok, 3'lü gruplar halinde nokta)
        const intWithDots = text.match(/([\d]{1,3}(?:\.[\d]{3})+)\b/);
        if (intWithDots) {
            const val = parseFloat(intWithDots[1].replace(/\./g, ''));
            if (!isNaN(val) && val > 0) return val;
        }

        // 5) Son çare: sadece rakamlar
        const digits = text.replace(/[^\d]/g, '');
        const val = parseFloat(digits);
        return (!isNaN(val) && val > 0) ? val : 0;
    }

    async _autoScroll(page) {
        await page.evaluate(async () => {
            await new Promise((resolve) => {
                let totalHeight = 0;
                const distance = 400;
                const timer = setInterval(() => {
                    window.scrollBy(0, distance);
                    totalHeight += distance;
                    if (totalHeight >= Math.min(document.body.scrollHeight, 4000)) {
                        clearInterval(timer);
                        window.scrollTo(0, 0);
                        resolve();
                    }
                }, 150);
            });
        });
    }
}

module.exports = new ScraperService();