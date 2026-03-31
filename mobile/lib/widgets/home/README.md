# Home Widgets Directory

Ana sayfada kullanılan bileşenleri içerir.

## Son Değişiklikler (31.03.2026)
- **home_app_bar.dart:**
    - Bildirim iconuna dinamik badge desteği eklendi.
    - İzin yoksa `!`, varsa okunmamış bildirim sayısı (9+ sınırı ile) gösteriliyor.

### Mimari Kararlar
- State-aware UI prensibi uygulanarak, bildirim ikonu `NotificationProvider`'daki güncel duruma göre kendini güncelliyor.
