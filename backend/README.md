# Backend Documentation - Tracking Project

Bu dosya, projenin backend tarafındaki dosya yapısını ve her bir bileşenin ne işe yaradığını açıklar. Backend, Node.js ve Express.js kullanılarak geliştirilmiştir ve MSSQL veritabanı ile çalışır. Ürün fiyatlarını takip etmek için Puppeteer tabanlı bir scraping sistemi kullanır.

## Klasör Yapısı ve Dosya Açıklamaları

### Ana Dizin (`/backend`)
- **`server.js`**: Uygulamanın giriş noktasıdır. Express sunucusunu ayarlar, veritabanı bağlantısını başlatır, rotaları (routes) ve zamanlanmış görevleri (cron jobs) kaydeder.
- **`.env`**: Port, veritabanı bağlantı bilgileri ve diğer hassas yapılandırma ayarlarını içerir. (Güvenlik nedeniyle `.gitignore`'a eklenmelidir).
- **`package.json`**: Proje bağımlılıklarını (Express, Puppeteer, Node-cron vb.) ve scriptleri içerir.
- **`update_schema.js`**: Veritabanı şemasını güncellemek veya yeni tablolar oluşturmak için kullanılan bir yardımcı scripttir.
- **`debug_sites.js`, `hepsi_seller_debug.js`, `test_4sites.js`**: Scraping servisinin farklı siteler (Trendyol, Hepsiburada, N11, Amazon) üzerinde doğru çalışıp çalışmadığını test etmek için kullanılan hata ayıklama dosyalarıdır.

### Kaynak Kodu (`/backend/src`)

#### `config/`
- **`db.js`**: MSSQL veritabanı bağlantı konfigürasyonunu ve bağlantı havuzu (connection pool) yönetimini sağlar.

#### `controllers/`
Bu klasör, istemciden gelen istekleri (request) işleyen ve yanıtları (response) dönen mantığı içerir:
- **`authController.js`**: Kullanıcı kayıt, giriş ve profil işlemleri ile ilgili mantığı yönetir.
- **`productController.js`**: Ürün ekleme, silme, listeleme ve takip edilen ürünlerin yönetimi işlemlerini yapar.
- **`notificationController.js`**: Kullanıcılara gönderilen fiyat düşüşü ve diğer sistem bildirimlerinin yönetimini sağlar.

#### `routes/`
API uç noktalarını (endpoints) ve bu uç noktaların hangi controller fonksiyonlarını çağıracağını tanımlar:
- **`authRoutes.js`**: `/api/auth` altındaki rotalar.
- **`productRoutes.js`**: `/api/products` altındaki rotalar.
- **`notificationRoutes.js`**: `/api/notifications` altındaki rotalar.

#### `services/`
- **`scraperService.js`**: Backend'in kalbidir. Puppeteer kullanarak bir ürün linkinden fiyat, başlık ve görselleri çeken karmaşık bir scraping motorudur. Trendyol, Hepsiburada, N11 ve Amazon için özel seçiciler (selectors) ve bot koruma atlama (stealth) mekanizmaları içerir.
- **`emailService.js`**: Kullanıcılara e-posta bildirimi göndermek için kullanılan yardımcı servistir.

#### `jobs/`
- **`priceCheckJob.js`**: Arka planda çalışan zamanlanmış bir görevdir (`node-cron`). Veritabanındaki tüm ürünleri belirli aralıklarla (günde 4 kez) kontrol eder, fiyat değişikliği varsa veritabanını günceller ve hedef fiyata düşen ürünler için kullanıcılara bildirim oluşturur.

#### `middleware/`
- **`authMiddleware.js`**: Gelen isteklerin yetkili olup olmadığını kontrol eden (JWT verification) bir ara katmandır.

#### `utils/`
- Diğer yardımcı fonksiyonlar ve genel amaçlı servisler burada yer alır.

## Mimari Kararlar
- **Modular Yapı:** Rotalar, kontroller ve servisler birbirinden bağımsız çalışacak şekilde tasarlanmıştır. Bu sayede kodun test edilebilirliği ve bakımı kolaylaşır.
- **Scraping Güvenilirliği:** `scraperService.js` içinde JSON-LD verileri ve window.model gibi gizli script verileri kullanılarak fiyat doğruluğu artırılmıştır.
- **Zamanlanmış Görevler:** Fiyat kontrolleri sunucu kaynaklarını verimli kullanmak adına belirli saatlerde (09:00, 13:00, 18:00, 21:00) otomatik olarak yapılır.
