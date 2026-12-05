-- ======================================================
-- SiteConfigs Güncelleme Scripti
-- Yeni siteler ekleniyor ve mevcutlar optimize ediliyor.
-- ======================================================

-- IDEFIX
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'idefix.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('idefix.com', 
        '["span.text-primary-700", ".price", ".product-price"]', 
        '["h1"]', 
        '["[data-testid=''product-image''] img", ".product-image img"]', 
        '[".product-thumbnails img"]', 1);

-- MEDIAMARKT
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'mediamarkt.com.tr')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('mediamarkt.com.tr', 
        '["[data-testid=''price-amount'']", ".price"]', 
        '["h1"]', 
        '["pdp-gallery-image img", ".product-image img"]', 
        '["pdp-gallery-thumbnails img"]', 1);

-- CASPER
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'casper.com.tr')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('casper.com.tr', 
        '["div.product-price", ".price"]', 
        '["h1"]', 
        '["div.product-image img"]', 
        '["div.product-gallery img"]', 1);

-- MONSTER NOTEBOOK
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'monsternotebook.com.tr')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('monsternotebook.com.tr', 
        '["div.product-price", ".price"]', 
        '["h1"]', 
        '["div.product-image img"]', 
        '["div.product-gallery img"]', 1);

-- HP STORE
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'hpstore.com.tr')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('hpstore.com.tr', 
        '["span.price", ".price"]', 
        '["h1"]', 
        '["div.product-image img"]', 
        '["div.product-gallery img"]', 1);

-- LAPTOP.COM.TR
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'laptop.com.tr')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('laptop.com.tr', 
        '["p.price .amount", "span.price", ".amount"]', 
        '["h1.product_title"]', 
        '["div.woocommerce-product-gallery__image img"]', 
        '["ol.flex-control-nav img"]', 1);

-- TEKNOSA
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'teknosa.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('teknosa.com', 
        '["span.pdp-price", ".price"]', 
        '["h1"]', 
        '["div.pdp-image img"]', 
        '["div.pdp-thumbnails img"]', 1);

-- ITOPYA
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'itopya.com')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('itopya.com', 
        '["div.product-detail-price", ".price"]', 
        '["h1"]', 
        '["div.swiper-slide-active img"]', 
        '["div.swiper-slide img"]', 1);

-- GAMING.GEN.TR
IF NOT EXISTS (SELECT 1 FROM SiteConfigs WHERE Domain = 'gaming.gen.tr')
INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES ('gaming.gen.tr', 
        '["p.price .woocommerce-Price-amount bdi", ".price"]', 
        '["h1.product_title"]', 
        '["div.woocommerce-product-gallery__image img"]', 
        '["ul.flex-control-thumbs img"]', 1);

-- INCEHESAP FIX
UPDATE SiteConfigs 
SET TitleSelectors = '["h1"]',
    PriceSelectors = '["div.price", ".product-price"]',
    GallerySelectors = '["div.pro-thumb img", ".gallery img"]',
    ImageSelectors = '["#gallery-main img", "img.img-responsive"]'
WHERE Domain = 'incehesap.com';

SELECT * FROM SiteConfigs;
