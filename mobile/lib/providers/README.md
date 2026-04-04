# Providers Directory

Bu dizin, uygulamanın state management (Riverpod) mantığını içerir.

## Son Değişiklikler (04.04.2026)
- **product_detail_provider.dart:** [YENİ] Ürün detay sayfası için State ve Controller sınıfları.
- **analysis_provider.dart:** [YENİ] Analiz ekranı istatistikleri ve platform renk yönetimi.
- **auth_provider.dart:** Kayıt (register) ve profil güncelleme (updateProfile) metodlarına kapsamlı doğrulama ve state yönetimi eklendi.

### Mimari Kararlar
- **MVVM:** Tüm state yönetimi Provider/Notifier katmanına çekildi. UI katmanı stateless/statelss consumer widget'lara dönüştürülerek sadeleştirildi.
