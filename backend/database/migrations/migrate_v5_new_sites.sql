-- ======================================================
-- SiteConfigs V5 - Yeni Site Destekleri
-- Çiçeksepeti, Zara, AliExpress, Temu ve Moda Siteleri
-- ======================================================

-- 1. LC WAIKIKI
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'lcwaikiki.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('lcwaikiki.com', '["div.price", ".product-price"]', '["h1"]', '["img.product-image"]', '["div.product-gallery img"]', 1);

-- 2. DEFACTO
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'defacto.com.tr')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('defacto.com.tr', '["div.product-price", ".product-detail__price"]', '["h1", ".product-title"]', '["img.product-card-image", ".product-detail__image"]', '["div.product-gallery img"]', 1);

-- 3. KOTON
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'koton.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('koton.com', '["div.price", ".normalPrice"]', '["h1"]', '["img.product-image"]', '["div.product-gallery img"]', 1);

-- 4. MAVI
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'mavi.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('mavi.com', '["div.price__current", ".price"]', '["h1", ".product__title"]', '["img.product__image"]', '["div.product-gallery img"]', 1);

-- 5. CICEKSEPETI
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'ciceksepeti.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('ciceksepeti.com', '["div.js-price-current", ".price__current"]', '["h1.js-product-title", ".product__name"]', '["img.js-product-image"]', '["div.product-gallery img"]', 1);

-- 6. ALIEXPRESS
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'aliexpress.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('aliexpress.com', '["div.product-price-value", "[class*=''price--productPrice'']"]', '["h1", ".product-title-text"]', '["img.magnifier--image--"]', '["div.slider--img-- img"]', 1);

-- 7. TEMU
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'temu.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('temu.com', '["[class*=''price_'']"]', '["h1"]', '["[class*=''mainImage_''] img"]', '["[class*=''thumb_''] img"]', 1);

-- 8. ZARA
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'zara.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('zara.com', '["span.money-amount__main"]', '["h1.product-detail-info__header-name"]', '["img.product-detail-image"]', '["div.product-detail-gallery img"]', 1);

-- 9. H&M
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'hm.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('hm.com', '["span.price-value"]', '["h1"]', '["img.product-detail-main-image"]', '["div.product-detail-thumbnails img"]', 1);

-- 10. WATSONS
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'watsons.com.tr')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('watsons.com.tr', '["div.price", ".product-price"]', '["h1"]', '["img.product-image"]', '["div.product-gallery img"]', 1);

-- 11. GRATIS
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'gratis.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('gratis.com', '["div.price", ".product-price"]', '["h1"]', '["img.product-image"]', '["div.product-gallery img"]', 1);

-- 12. BOYNER
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'boyner.com.tr')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('boyner.com.tr', '["div.price", ".product-price"]', '["h1"]', '["img.product-image"]', '["div.product-gallery img"]', 1);

-- 13. PENTI
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'penti.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('penti.com', '["div.price", ".product-price"]', '["h1"]', '["img.product-image"]', '["div.product-gallery img"]', 1);

-- 14. E-BEBEK
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'ebebek.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('ebebek.com', '["div.price", ".product-price"]', '["h1"]', '["img.product-image"]', '["div.product-gallery img"]', 1);

-- 15. FLO
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'flo.com.tr')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('flo.com.tr', '["div.price", ".product-price"]', '["h1"]', '["img.product-image"]', '["div.product-gallery img"]', 1);

SELECT Domain FROM SiteConfigs;
