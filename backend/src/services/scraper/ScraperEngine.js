const BrowserManager = require('./BrowserManager');

class ScraperEngine {
    constructor() {
        this.BLOCKED_PATTERNS = [
            'cargo-logo', 'shipping-logo', 'payment-methods', 'low-price', 'cheap', 'gift',
            'no-image', 'empty', 'blank', 'placeholder', 'gorsel-yok', 'image-not-found',
            'badge', 'trust', 'secure', 'delivery-icon', 'amazon-choice', 'prime-logo',
            'logo', 'header', 'footer', 'banner', 'vtn-logo', 'icon'
        ];
    }

    async scrape(url, config) {
        let browser;
        try {
            browser = await BrowserManager.getBrowser();
            const page = await browser.newPage();
            await BrowserManager.setupPage(page);

            // Cloudflare/Bot bypass (Hepsiburada/Incehesap özel)
            if (config.useCloudflare) {
                const domain = new URL(url).origin;
                await page.goto(domain, { waitUntil: 'domcontentloaded', timeout: 30000 });
                await new Promise(r => setTimeout(r, 2000));
            }

            await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 60000 });
            await new Promise(r => setTimeout(r, 5000)); // Sayfanın oturması için kısa bekleme

            // J-SON-LD ve DOM Taraması
            const data = await page.evaluate((cfg, blockedPatterns) => {
                const siteType = cfg.siteType;

                function toAbsoluteUrl(src) {
                    if (!src) return '';
                    if (src.startsWith('http')) return src;
                    if (src.startsWith('//')) return 'https:' + src;
                    if (src.startsWith('/')) return window.location.origin + src;
                    return window.location.origin + '/' + (src.startsWith('/') ? src.substring(1) : src);
                }

                function isProductImage(src, el = null) {
                    const absoluteSrc = toAbsoluteUrl(src);
                    if (!absoluteSrc) return false;
                    const lower = absoluteSrc.toLowerCase();
                    const isBlocked = blockedPatterns.some(p => lower.includes(p));
                    if (isBlocked) return false;
                    if (lower.includes('.svg') || lower.includes('.gif')) return false;

                    const isWhiteListed = [
                        'hepsiburada.net', 'cdn.dsmcdn.com', 'n11.com/v8/', 
                        'media-amazon.com', 'laptop.com.tr/wp-content/uploads',
                        'incehesap.com/resim', 'vatanbilgisayar.com/resim',
                        'mediamarkt.com.tr/media'
                    ].some(domain => lower.includes(domain));
                    
                    if (isWhiteListed) return true;
                    if (el) {
                        const area = (el.naturalWidth * el.naturalHeight) || (el.width * el.height);
                        if (area > 0 && area < 10000) return false; 
                    }
                    return true;
                }

                // 1) FİYAT BULMA
                let priceText = '';
                let bestPriceScore = -1;

                for (const sel of cfg.priceSelectors) {
                    const elements = document.querySelectorAll(sel);
                    elements.forEach(el => {
                        if (el && el.innerText.trim()) {
                            let score = 0;
                            const txt = el.innerText.trim();
                            
                            // Ana içerik alanındaysa puanı uçur
                            if (el.closest('main') || el.closest('[class*="product-info"]') || el.closest('#product-info') || el.closest('.product-detail')) {
                                score += 1000;
                            }

                            // Öneri/Reklam/Liste alanındaysa puanı ciddi şekilde kır
                            // PTTAVM: article, .card__dfYph, ins- (Insider)
                            if (el.closest('article') || el.closest('[class*="card__"]') || el.closest('[class*="recommended"]') || 
                                el.closest('[class*="similar"]') || el.closest('[class*="suggestion"]') || 
                                el.closest('[class*="ins-"]') || el.closest('.product-list')) {
                                score -= 2000; // Ana içerik bonusunu sıfırlayıp negatif yap
                            }

                            if (score > bestPriceScore) {
                                bestPriceScore = score;
                                priceText = txt;
                            }
                        }
                    });
                    if (priceText && bestPriceScore >= 1000) break; // Eğer ana içerikte bulduysak diğer seçicilere bakmaya gerek yok
                }

                // 2) BAŞLIK BULMA
                let title = '';
                for (const sel of cfg.titleSelectors) {
                    const el = document.querySelector(sel);
                    if (el && el.innerText.trim()) {
                        title = el.innerText.trim();
                        break;
                    }
                }

                // 3) SATICI BULMA
                let seller = '';
                if (cfg.sellerSelectors) {
                    for (const sel of cfg.sellerSelectors) {
                        const el = document.querySelector(sel);
                        if (el && el.innerText.trim()) {
                            seller = el.innerText.trim();
                            break;
                        }
                    }
                }

                // 4) GÖRSEL BULMA (SCORING)
                let imageCandidates = [];
                const allImgs = Array.from(document.querySelectorAll('img'));
                allImgs.forEach(img => {
                    const src = img.src || img.getAttribute('data-src') || img.getAttribute('data-original');
                    if (src && isProductImage(src, img)) {
                        let score = 0;
                        const srcAbs = toAbsoluteUrl(src);
                        
                        // Eğer bu görsel DB'den gelen spesifik bir seçici ile eşleşiyorsa devasa puan ver
                        for (const sel of cfg.imageSelectors) {
                            if (img.matches(sel) || img.closest(sel)) {
                                score += 2000; 
                                break;
                            }
                        }

                        // Ana içerik alanındaysa puanı artır
                        if (img.closest('main') || img.closest('[class*="product-info"]') || img.closest('#product-info') || img.closest('.product-detail')) {
                            score += 500;
                        }

                        if (srcAbs.includes('product') || srcAbs.includes('detail')) score += 100;
                        if (siteType === 'incehesap' && srcAbs.includes('og_resimler')) score -= 500;
                        imageCandidates.push({ src: srcAbs, score });
                    }
                });

                imageCandidates.sort((a, b) => b.score - a.score);
                
                let coverImage = '';
                if (imageCandidates.length > 0) {
                    if (siteType === 'incehesap' && imageCandidates.length > 2) {
                        coverImage = imageCandidates[2].src; // Incehesap özel skip
                    } else {
                        // Diğer sitelerde (Amazon/Vatan vb) en yüksek puanlıyı al
                        coverImage = imageCandidates[0].src;
                    }
                }

                return { priceText, title, seller, coverImage, images: coverImage ? [coverImage] : [] };
            }, config, this.BLOCKED_PATTERNS);

            return data;
        } finally {
            if (browser) await browser.close();
        }
    }
}

module.exports = new ScraperEngine();
