import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import '../../utils/app_logger.dart';

/// Lokal bildirim gösterme ve tıklama olaylarını yönetir.
class LocalNotificationService {
  LocalNotificationService._();

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'price_drop_channel',
    'Fiyat Düşüşü Bildirimleri',
    description:
        'Ürün fiyatı hedef fiyatın altına düştüğünde bildirim alırsınız.',
    importance: Importance.high,
    enableVibration: true,
    playSound: true,
  );

  /// Bildirim altyapısını başlatır
  static Future<void> initialize() async {
    AppLogger.info('LocalNotificationService', 'Initializing...');

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: false, badge: false, sound: false);

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localNotifications.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: _onNotificationTapped,
      onDidReceiveBackgroundNotificationResponse: _onNotificationTapped,
    );

    // BÜYÜK YENİLİK: Uygulama KILLED durumundayken bildirimle açıldıysa yakala
    final NotificationAppLaunchDetails? launchDetails = await _localNotifications.getNotificationAppLaunchDetails();
    if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
      final response = launchDetails.notificationResponse;
      if (response != null) {
        // Kısa bir gecikme veriyoruz ki Router ve NavigatorKey hazır olsun
        Future.delayed(const Duration(milliseconds: 1000), () {
          _onNotificationTapped(response);
        });
      }
    }

    AppLogger.info('LocalNotificationService', 'Initialized');
  }

  /// Yeni bir bildirim gösterir
  static Future<void> showNotification(
    Map<String, dynamic> notif,
    int id,
  ) async {
    String title = 'Fiyat Düştü! 🎉';
    String body = notif['Message']?.toString() ?? '';

    if (notif['Type'] == 'PriceDrop' || notif['Type'] == 'price_drop') {
      final pName = notif['ProductName'] ?? 'Ürün';
      final cPrice = notif['CurrentPrice']?.toString() ?? '';
      final tPrice = notif['TargetPrice']?.toString() ?? '';
      body = '$pName → $cPrice TL (Hedef: $tPrice TL)';
    } else {
      title = notif['Title']?.toString() ?? title;
    }

    final productId = notif['ProductID']?.toString();
    final payload = productId != null
        ? jsonEncode({'productId': productId})
        : null;

    await _localNotifications.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );

    AppLogger.event('notification_shown_bg', {'id': id, 'title': title});
  }

  /// Bildirime tıklanınca çalışır
  @pragma('vm:entry-point')
  static void _onNotificationTapped(NotificationResponse response) {
    AppLogger.event('notification_tapped', {'payload': response.payload});
    _handleNavigation(response.payload);
  }

  static void _handleNavigation(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final productId = data['productId']?.toString();
      if (productId != null && productId.isNotEmpty) {
        final context = navigatorKey.currentContext;
        if (context != null && context.mounted) {
          // GoRouter push kullanımı
          context.push('/product-detail/$productId');
        }
      }
    } catch (e) {
      AppLogger.error('notification_navigation', e.toString());
    }
  }
}
