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
                const results = {
                    priceText: '',
                    title: '',
                    seller: '',
                    coverImage: '',
                    images: []
                };

                // Helper: JSON içinden anahtar ara (derin arama)
                function findInJson(obj, keys) {
                    if (!obj || typeof obj !== 'object') return null;
                    for (const key of keys) {
                        if (obj[key] !== undefined) return obj[key];
                    }
                    for (const k in obj) {
                        const val = findInJson(obj[k], keys);
                        if (val !== null) return val;
                    }
                    return null;
                }

                // 1) MASTER PARSING: JSON-LD, OG Tags, __INITIAL_STATE__
                try {
                    // JSON-LD
                    const scripts = Array.from(document.querySelectorAll('script[type="application/ld+json"]'));
                    for (const script of scripts) {
                        try {
                            const json = JSON.parse(script.innerText);
                            const price = findInJson(json, ['price', 'lowPrice', 'amount']);
                            const name = findInJson(json, ['name', 'headline', 'title']);
                            if (price) results.priceText = String(price);
                            if (name) results.title = name;
                        } catch (e) {}
                    }

                    // Open Graph & Meta Tags
                    const ogPrice = document.querySelector('meta[property="og:price:amount"]')?.content || 
                                   document.querySelector('meta[name="twitter:data1"]')?.content;
                    const ogTitle = document.querySelector('meta[property="og:title"]')?.content;
                    const ogImage = document.querySelector('meta[property="og:image"]')?.content;

                    if (ogPrice && !results.priceText) results.priceText = ogPrice;
                    if (ogTitle && !results.title) results.title = ogTitle;
                    if (ogImage && !results.coverImage) results.coverImage = ogImage;

                    // Script states (Trendyol/Hepsiburada vb)
                    const stateScripts = Array.from(document.querySelectorAll('script')).filter(s => 
                        s.innerText.includes('__INITIAL_STATE__') || 
                        s.innerText.includes('window.product') ||
                        s.innerText.includes('__PRODUCT_DETAIL_APP_INITIAL_STATE__')
                    );
                    
                    for (const s of stateScripts) {
                        const text = s.innerText;
                        // Regex ile basit eşleşme araması (çok ağır parse etmeden)
                        const pMatch = text.match(/"price"\s*:\s*(\d+(\.\d+)?)/i) || text.match(/sellingPrice\s*:\s*(\d+(\.\d+)?)/i);
                        if (pMatch && !results.priceText) results.priceText = pMatch[1];
                    }
                } catch (e) {
                    console.error('Master Parsing Error:', e);
                }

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

                // 2) DOM FALLBACK: SELECTORS (Meta datası eksikse veya daha doğruysa)
                // FİYAT
                let bestPriceScore = -1;
                for (const sel of cfg.priceSelectors) {
                    const elements = document.querySelectorAll(sel);
                    elements.forEach(el => {
                        if (el) {
                            let txt = (el.innerText || el.getAttribute('content') || '').trim();
                            if (txt) {
                                let score = 0;
                                if (el.closest('main') || el.closest('[class*="product-info"]') || el.closest('#product-info') || el.closest('.product-detail')) {
                                    score += 1000;
                                }
                                if (el.closest('article') || el.closest('[class*="card__"]') || el.closest('[class*="recommended"]') || 
                                    el.closest('[class*="similar"]') || el.closest('[class*="suggestion"]') || 
                                    el.closest('[class*="ins-"]') || el.closest('.product-list')) {
                                    score -= 2000;
                                }
                                if (score > bestPriceScore) {
                                    bestPriceScore = score;
                                    results.priceText = txt;
                                }
                            }
                        }
                    });
                    if (results.priceText && bestPriceScore >= 1000) break;
                }

                // BAŞLIK
                if (!results.title) {
                    for (const sel of cfg.titleSelectors) {
                        const el = document.querySelector(sel);
                        if (el) {
                            const val = (el.innerText || el.getAttribute('content') || '').trim();
                            if (val) {
                                results.title = val;
                                break;
                            }
                        }
                    }
                }

                // SATICI
                if (cfg.sellerSelectors) {
                    for (const sel of cfg.sellerSelectors) {
                        const el = document.querySelector(sel);
                        if (el) {
                            const val = (el.innerText || el.getAttribute('content') || '').trim();
                            if (val) {
                                results.seller = val;
                                break;
                            }
                        }
                    }
                }

                // GÖRSEL (SCORING)
                let imageCandidates = [];
                let galleryImages = new Set();
                
                const allImgs = Array.from(document.querySelectorAll('img'));
                allImgs.forEach(img => {
                    const src = img.src || img.getAttribute('data-src') || img.getAttribute('data-original');
                    if (src && isProductImage(src, img)) {
                        let score = 0;
                        const srcAbs = toAbsoluteUrl(src);
                        for (const sel of cfg.imageSelectors) {
                            if (img.matches(sel) || img.closest(sel)) {
                                score += 2000; 
                                break;
                            }
                        }
                        if (cfg.gallerySelectors) {
                            for (const sel of cfg.gallerySelectors) {
                                if (img.matches(sel) || img.closest(sel)) {
                                    score += 1000;
                                    galleryImages.add(srcAbs);
                                    break;
                                }
                            }
                        }
                        if (img.closest('main') || img.closest('[class*="product-info"]') || img.closest('#product-info') || img.closest('.product-detail')) {
                            score += 500;
                        }
                        if (srcAbs.includes('product') || srcAbs.includes('detail')) score += 100;
                        imageCandidates.push({ src: srcAbs, score });
                    }
                });

                imageCandidates.sort((a, b) => b.score - a.score);
                
                let coverImg = results.coverImage || '';
                if (!coverImg && imageCandidates.length > 0) {
                    if (cfg.siteType === 'incehesap' && imageCandidates.length > 2) {
                        coverImg = imageCandidates[2].src;
                    } else {
                        coverImg = imageCandidates[0].src;
                    }
                }

                if (coverImg) galleryImages.add(coverImg);
                const finalImages = Array.from(galleryImages);
                if (coverImg && finalImages.indexOf(coverImg) > 0) {
                    finalImages.splice(finalImages.indexOf(coverImg), 1);
                    finalImages.unshift(coverImg);
                }

                return { 
                    priceText: results.priceText, 
                    title: results.title, 
                    seller: results.seller, 
                    coverImage: coverImg, 
                    images: finalImages.length > 0 ? finalImages : (coverImg ? [coverImg] : []) 
                };
            }, config, this.BLOCKED_PATTERNS);

            return data;
        } finally {
            if (browser) await browser.close();
        }
    }
}

module.exports = new ScraperEngine();
