import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Uygulama arka planda olduğunda gelen FCM mesajlarını işler.
/// Bu fonksiyon top-level (global) olmak zorunda.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('🔔 [BG] FCM mesajı alındı: ${message.messageId}');
}

/// FcmService
/// Firebase Cloud Messaging token yönetimi ve bildirim kanalı kurulumu.
/// Tek sorumluluk: FCM izinlerini al, token'ı backend'e gönder.
class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotif = FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'price_drop_channel',
    'Fiyat Düşüşleri',
    description: 'Takip ettiğiniz ürünlerin fiyat düşüşleri.',
    importance: Importance.high,
    playSound: true,
  );

  /// Tüm FCM kurulumunu başlat
  Future<void> initialize({required Future<void> Function(String token) onTokenReceived}) async {
    // 1. Arka plan mesaj handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 2. iOS / Android bildirim izni iste
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('🔕 FCM izni reddedildi.');
      return;
    }

    // 3. Android bildirim kanalını oluştur
    if (!kIsWeb && Platform.isAndroid) {
      await _localNotif
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
    }

    // 4. FCM token al ve backend'e gönder
    final token = await _fcm.getToken();
    if (token != null) {
      debugPrint('📱 FCM Token: $token');
      await onTokenReceived(token);
    }

    // Token yenilendiğinde otomatik güncelle
    _fcm.onTokenRefresh.listen((newToken) async {
      debugPrint('♻️ FCM Token yenilendi');
      await onTokenReceived(newToken);
    });

    // 5. Ön planda bildirim gösterimi
    FirebaseMessaging.onMessage.listen(_showForegroundNotification);

    // 6. Bildirime tıklanınca uygulama açılma
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('🔗 Bildirime tıklandı: ${message.data}');
    });
  }

  /// Ön planda gelen bildirimleri yerel bildirim olarak göster
  void _showForegroundNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotif.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
}
