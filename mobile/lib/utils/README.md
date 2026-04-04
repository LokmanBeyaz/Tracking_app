# Utils Directory

Genel yardımcı sınıflar ve extension'lar burada yer alır.

## Son Değişiklikler (04.04.2026)
- **date_utils_helper.dart:** 
    - `formatRelativeTime` metoduna gün bazlı gösterim desteği eklendi.
    - Zaman hiyerarşisi (dakika -> saat -> gün -> tarih) uygulandı.
    - "Takibe başlandı: [Tarih]" fallback mekanizması eklendi.

### Mimari Kararlar
- Veri formatlama mantığının merkezi olarak yönetilmesi, uygulama genelinde tutarlılık sağlar (DRY prensibi).
