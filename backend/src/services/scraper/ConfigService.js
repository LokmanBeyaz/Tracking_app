const { sql, connectDB } = require('../../config/db');

class ConfigService {
    constructor() {
        this.cache = new Map();
        this.cacheTTL = 1000 * 60 * 10; // 10 dakika cache
    }

    async getConfig(url) {
        try {
            const domain = this._extractDomain(url);
            
            // Cache kontrolü
            if (this.cache.has(domain)) {
                const cached = this.cache.get(domain);
                if (Date.now() - cached.timestamp < this.cacheTTL) {
                    return cached.data;
                }
            }

            const pool = await connectDB();
            const result = await pool.request()
                .input('Domain', sql.NVarChar, domain)
                .query('SELECT * FROM SiteConfigs WHERE Domain = @Domain AND IsActive = 1');

            if (result.recordset.length > 0) {
                const raw = result.recordset[0];
                const config = {
                    domain: raw.Domain,
                    priceSelectors: JSON.parse(raw.PriceSelectors),
                    titleSelectors: JSON.parse(raw.TitleSelectors),
                    imageSelectors: JSON.parse(raw.ImageSelectors),
                    gallerySelectors: JSON.parse(raw.GallerySelectors || '[]'),
                    sellerSelectors: JSON.parse(raw.SellerSelectors || '[]'),
                    useCloudflare: raw.UseCloudflare,
                    useJsonLd: raw.UseJsonLd,
                    siteType: domain.split('.')[0]
                };

                this.cache.set(domain, { data: config, timestamp: Date.now() });
                return config;
            }

            return null; // Desteklenmiyor
        } catch (err) {
            console.error('❌ ConfigService Error:', err);
            return null;
        }
    }

    _extractDomain(url) {
        try {
            const parsed = new URL(url);
            let host = parsed.hostname.toLowerCase();
            if (host.startsWith('www.')) host = host.substring(4);
            return host;
        } catch (e) {
            return '';
        }
    }
}

module.exports = new ConfigService();
