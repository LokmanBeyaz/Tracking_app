const ConfigService = require('./scraper/ConfigService');
const ScraperEngine = require('./scraper/ScraperEngine');

class ScraperService {
    /**
     * Ürün verilerini çeker (Master Scraper Entry Point)
     */
    async scrapeProduct(url) {
        console.log(`🌐 Scrape işlemi başlıyor: ${url}`);
        
        try {
            // 1) Site Yapılandırmasını DB'den al
            const config = await ConfigService.getConfig(url);
            
            if (!config) {
                console.warn(`⚠️ Site desteklenmiyor: ${url}`);
                throw new Error('SITE_NOT_SUPPORTED');
            }

            console.log(`📡 Site Tanındı: ${config.domain}`);

            // 2) Scraper Engine'i çalıştır
            const rawData = await ScraperEngine.scrape(url, config);

            // 3) Veriyi Temizle ve Formatla
            const finalPrice = this._parsePrice(rawData.priceText);
            
            // Absürt fiyat kontrolü (Master Level Anti-SSD/RAM)
            if (finalPrice > 0 && finalPrice < 1000) {
                // Eğer ürün laptop ise ve fiyat 1000 TL altıysa, muhtemelen bir parçayı (SSD vb) yakaladık.
                if (rawData.title.toLowerCase().includes('laptop') || rawData.title.toLowerCase().includes('notebook')) {
                     console.warn(`⚠️ Absürt düşük fiyat yakalandı (${finalPrice} TL). Laptop başlığı şüpheli!`);
                     // Burada bir fallback veya null dönebiliriz.
                }
            }

            console.log(`💰 Sonuç Fiyat: ${finalPrice} TL`);

            return {
                title: (rawData.title || 'İsimsiz Ürün').substring(0, 200),
                seller: rawData.seller || '',
                image: rawData.coverImage,
                images: rawData.images || [],
                price: finalPrice,
                siteName: config.domain
            };

        } catch (error) {
            console.error('❌ ScraperService Error:', error.message);
            throw error;
        }
    }

    _parsePrice(rawText) {
        if (!rawText) return 0;
        
        // Temizle ve boşlukları normalize et
        let text = rawText.replace(/[\n\r\t]/g, ' ').replace(/\s+/g, ' ').trim();
        
        // Eğer birden fazla fiyat grubu varsa (örn: "44.999,00 TL 42.929,05 TL"), 
        // Genellikle en sondaki indirimli fiyattır.
        const priceMatches = text.match(/\d+[\d.,]*/g);
        if (priceMatches && priceMatches.length > 1) {
            // En sondaki geçerli fiyatı seç (TL/₺ sonrasında gelebilir)
            // Ama bazen birimler rakamdan önce gelebilir, bu yüzden sayısal karakter yoğunluğu en fazla olan son grubu alalım
             text = priceMatches[priceMatches.length - 1];
        }

        text = text.replace(/[^\d.,]/g, '');

        if (text.includes(',')) {
            text = text.replace(/\./g, ''); 
            text = text.replace(',', '.'); 
        } else {
            const parts = text.split('.');
            if (parts.length > 2) {
                text = text.replace(/\./g, '');
            } else if (parts.length === 2) {
                if (parts[1].length > 2) {
                    text = text.replace(/\./g, '');
                }
            }
        }
        return parseFloat(text) || 0;
    }
}

module.exports = new ScraperService();