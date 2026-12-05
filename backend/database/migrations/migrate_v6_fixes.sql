-- ======================================================
-- SiteConfigs V6 - Hata Düzeltmeleri (Fixes)
-- Itopya, Teknosa, Amazon, PttAVM, Incehesap, Idefix, MediaMarkt, Casper
-- ======================================================

-- 1. ITOPYA (Resim ve Fiyat Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1"]',
    PriceSelectors = '["div.btn-detail-price strong", ".price"]',
    ImageSelectors = '["div.product-images div.swiper-slide-active img", ".product-image img"]'
WHERE Domain = 'itopya.com';

-- 2. TEKNOSA (Fiyat Yanlış Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1.pdp-product-name", "h1"]',
    PriceSelectors = '["div.pdp-price span.current-price", ".pdp-price-box"]',
    ImageSelectors = '["div.pdp-image img"]'
WHERE Domain = 'teknosa.com';

-- 3. AMAZON (Görsel ve Bilgi Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["#productTitle"]',
    PriceSelectors = '["span.a-price span.a-offscreen", "span.a-price-whole", "#priceblock_ourprice"]',
    ImageSelectors = '["img#landingImage", "#main-image-container img"]'
WHERE Domain = 'amazon.com.tr';

-- 4. PTTAVM (İsim Yanlış Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1", "div.pd-title-name"]',
    PriceSelectors = '["div.pd-price-discount", ".pd-price-current"]',
    ImageSelectors = '["div.pd-img-main img"]'
WHERE Domain = 'pttavm.com';

-- 5. INCEHESAP (Görsel Yanlış Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1"]',
    PriceSelectors = '["div.price", ".price-current"]',
    ImageSelectors = '["div#gallery-main img", "img.img-responsive"]'
WHERE Domain = 'incehesap.com';

-- 6. IDEFIX (Görsel Gelmiyor Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1"]',
    PriceSelectors = '["span.price-current", ".total-price"]',
    ImageSelectors = '["div.product-image-container img", "[data-testid=''product-image''] img"]'
WHERE Domain = 'idefix.com';

-- 7. MEDIAMARKT (İsim Yanlış Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1", ".pdp-product-name"]',
    PriceSelectors = '["div.price", "[data-testid=''price-amount'']"]',
    ImageSelectors = '["div.product-images img", "pdp-gallery-image img"]'
WHERE Domain = 'mediamarkt.com.tr';

-- 8. CASPER (İsim Yanlış Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1", "div.product-detail-name"]',
    PriceSelectors = '["div.price"]',
    ImageSelectors = '["div.product-image img"]'
WHERE Domain = 'casper.com.tr';

SELECT Domain, TitleSelectors, PriceSelectors FROM SiteConfigs WHERE Domain IN 
('itopya.com', 'teknosa.com', 'amazon.com.tr', 'pttavm.com', 'incehesap.com', 'idefix.com', 'mediamarkt.com.tr', 'casper.com.tr');
