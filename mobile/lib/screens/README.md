# Screens Directory

Uygulamanın ana ekranlarını içerir.

- `main_screen.dart`: Alt navigasyon çubuğuna sahip ana iskelet ekranı.

## Son Değişiklikler (31.03.2026)
- **notification_screen.dart:**
    - Bildirim izni yoksa gösterilecek dinamik **İzin İsteme Kartı** eklendi.
    - Bildirim listesi boş olduğunda "boş sayfa" görünümü sağlandı.
    - `initState` içerisinde izin durumu kontrolü eklendi.

### Mimari Kararlar
- Kullanıcı deneyimini artırmak için izin talebi uygulama açılışından alınıp ilgili sayfaya (NotificationScreen) taşındı.
