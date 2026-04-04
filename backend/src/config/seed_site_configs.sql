-- ======================================================
-- SiteConfigs Tablosu Seed Verileri
-- Desteklenen siteler için güncel seçiciler (Selectors)
-- ======================================================

DELETE FROM SiteConfigs; -- Mevcut (boş olsa da) verileri temizle

INSERT INTO SiteConfigs (Domain, PriceSelectors, TitleSelectors, ImageSelectors, GallerySelectors, IsActive)
VALUES 
-- TRENDYOL
('trendyol.com', 
 '["span.prc-dsc", "div.product-price-container span"]', 
 '["h1.pr-nm", "span.product-name"]', 
 '["#tyvj-image-gallery .base-product-image", ".product-container img"]', 
 '["#tyvj-image-gallery .styles-module_slider__1k5Wp img"]', 1),

-- HEPSIBURADA
('hepsiburada.com', 
 '["span[data-test-id=''price-current-price'']", "#offering-price"]', 
 '["h1[data-test-id=''product-name'']", ".product-name"]', 
 '["#product-gallery .product-image", ".product-image-container img"]', 
 '["#product-gallery .thumbnails img"]', 1),

-- N11
('n11.com', 
 '["ins", ".newPrice ins"]', 
 '["h1.proName", ".product-name"]', 
 '["#imgHolder img", ".imgObj img"]', 
 '["#thumbHolder img"]', 1),

-- AMAZON
('amazon.com.tr', 
 '["span.a-price-whole", "#priceblock_ourprice", ".a-offscreen"]', 
 '["#productTitle", "span.product-title-word-break"]', 
 '["img#landingImage", "#main-image-container img"]', 
 '["#altImages img", ".a-button-thumbnail img"]', 1),

-- VATAN BILGISAYAR
('vatanbilgisayar.com', 
 '["span.product-list__price", ".price"]', 
 '["h1.product-list__product-name", ".product-name"]', 
 '["img.main-img", "#product-detail-gallery img"]', 
 '["div.thumb-item img", ".gallery-thumbs img"]', 1),

-- PTT AVM
('pttavm.com', 
 '["div.price-box .price", ".product-price"]', 
 '["h1.product-name", ".product-title"]', 
 '["div.product-image img", ".main-image"]', 
 '["div.thumb-item img"]', 1),

-- INCEHESAP
('incehesap.com', 
 '["div.cur-price", ".product-price"]', 
 '["h1.pro-name", ".product-title"]', 
 '["img.img-responsive", "#product-main-image"]', 
 '["div.pro-thumb img"]', 1);

SELECT * FROM SiteConfigs;
GO
