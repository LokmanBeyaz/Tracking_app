const puppeteer = require('puppeteer');

class BrowserManager {
    constructor() {
        this.userAgentList = [
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1'
        ];
    }

    async getBrowser() {
        return await puppeteer.launch({
            headless: 'new',
            args: [
                '--no-sandbox',
                '--disable-setuid-sandbox',
                '--disable-blink-features=AutomationControlled',
                '--disable-infobars',
                '--window-size=1920,1080',
                '--user-agent=' + this._getRandomUserAgent()
            ]
        });
    }

    async setupPage(page) {
        // Otomasyon belirtilerini gizle
        await page.evaluateOnNewDocument(() => {
            Object.defineProperty(navigator, 'webdriver', { get: () => false });
        });

        await page.setViewport({ width: 1280, height: 800 });
        
        // Gereksiz kaynakları engelle (hız için)
        await page.setRequestInterception(true);
        page.on('request', (req) => {
            const type = req.resourceType();
            if (['image', 'font', 'stylesheet', 'media'].includes(type)) {
                // Eğer site CSS'e çok muhtaçsa stylesheet'i serbest bırakabiliriz ama hız için genelde engellenir.
                // Bazı siteler stylesheet olmadan fiyatı render etmez, bu yüzden stylesheet'i şimdilik açık bırakıyoruz.
                if (type === 'stylesheet') return req.continue();
                return req.abort();
            }
            req.continue();
        });
    }

    _getRandomUserAgent() {
        return this.userAgentList[Math.floor(Math.random() * this.userAgentList.length)];
    }
}

module.exports = new BrowserManager();
