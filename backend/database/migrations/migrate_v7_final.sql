-- ======================================================
-- SiteConfigs V7 - Nihai İyileştirmeler (Final Refinements)
-- Amazon, MediaMarkt, Itopya, PttAVM, Idefix, Casper
-- ======================================================

-- 1. AMAZON (Meta Tag Öncelikli)
UPDATE SiteConfigs 
SET TitleSelectors = '["meta[property=''og:title'']", "#productTitle"]',
    PriceSelectors = '["meta[property=''product:price:amount'']", "span.a-price span.a-offscreen", "span.a-price-whole"]',
    ImageSelectors = '["meta[property=''og:image'']", "img#landingImage"]'
WHERE Domain = 'amazon.com.tr';

-- 2. MEDIAMARKT (Meta Tag Öncelikli)
UPDATE SiteConfigs 
SET TitleSelectors = '["meta[property=''og:title'']", "h1", ".pdp-product-name"]',
    PriceSelectors = '["meta[property=''product:price:amount'']", "div.price", "[data-testid=''price-amount'']"]',
    ImageSelectors = '["meta[property=''og:image'']", "div.product-images img"]'
WHERE Domain = 'mediamarkt.com.tr';

-- 3. ITOPYA (Fiyat ve Slider Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1"]',
    PriceSelectors = '["span.new-price", ".product-price", ".btn-detail-price strong"]',
    ImageSelectors = '["div.product-images div.swiper-slide-active img", ".product-image img", "meta[property=''og:image'']"]'
WHERE Domain = 'itopya.com';

-- 4. PTTAVM (İsim ve Resim Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1.product-name", "h1"]',
    PriceSelectors = '["div.pd-price-discount", ".pd-price-current"]',
    ImageSelectors = '["div.pd-img-main img", "meta[property=''og:image'']"]'
WHERE Domain = 'pttavm.com';

-- 5. IDEFIX (Resim Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1"]',
    PriceSelectors = '["span.price-current", ".total-price"]',
    ImageSelectors = '["div.product-image-container img", "[data-testid=''product-image''] img", "meta[property=''og:image'']"]'
WHERE Domain = 'idefix.com';

-- 6. CASPER (İsim Fix)
UPDATE SiteConfigs 
SET TitleSelectors = '["h1.product-detail-name", "h1"]',
    PriceSelectors = '["div.price"]',
    ImageSelectors = '["div.product-image img", "meta[property=''og:image'']"]'
WHERE Domain = 'casper.com.tr';

-- 7. TEKNOSA (Fiyat Fix - Alternatif)
UPDATE SiteConfigs 
SET PriceSelectors = '["div.pdp-price span.current-price", "span.pdp-price", ".pdp-price-box"]'
WHERE Domain = 'teknosa.com';

SELECT Domain, TitleSelectors, PriceSelectors FROM SiteConfigs WHERE Domain IN 
('amazon.com.tr', 'mediamarkt.com.tr', 'itopya.com', 'pttavm.com', 'idefix.com', 'casper.com.tr', 'teknosa.com');
