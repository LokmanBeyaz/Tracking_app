# Screens Directory

Uygulamanın ana ekranlarını içerir.

- `main_screen.dart`: Alt navigasyon çubuğuna sahip ana iskelet ekranı.

## Son Değişiklikler (04.04.2026)
- **ProductDetailScreen:** MVVM mimarisine uygun olarak refaktörize edildi. Fiyat geçmişi mantığı controller'a taşındı.
- **AnalysisScreen:** Hesaplama yoğunluklu mantık `AnalysisController`'a devredildi, dosya boyutu ~250 satırın altına indirildi.
- **RegisterScreen & ProfileScreen:** İş mantığı ve doğrulama kısımları `AuthController`'a taşınarak UI katmanı sadeleştirildi.

### Mimari Kararlar
- **MVVM:** İş mantığı ve UI tam izolasyon içine alındı.
- **Complexity Control:** Hiçbir dosyanın 250 satırı geçmemesi sağlandı (Atomic Design).
