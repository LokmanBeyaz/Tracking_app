# Providers Directory

Bu dizin, uygulamanın state management (Riverpod) mantığını içerir.

## Son Değişiklikler (31.03.2026)
- **notification_provider.dart:** 
    - Bildirim izni durumu (`isPermissionGranted`) eklendi.
    - `checkPermissionStatus` ve `requestNotificationPermission` metodları eklendi.
    - Okunmamış bildirim sayısını hesaplayan `unreadCount` getter'ı eklendi.

### Mimari Kararlar
- MVVM mimarisine uygun olarak, izin yönetimi ve bildirim sayaç mantığı UI'dan ayırılıp provider seviyesine çekildi.
