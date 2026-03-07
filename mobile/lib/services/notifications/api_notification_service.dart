import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/app_logger.dart';
import 'local_notification_service.dart';

/// Backend'den bildirimleri çeker ve okunmamış olanları gösterir.
class ApiNotificationService {
  ApiNotificationService._();

  static const String _lastNotifKey = 'last_notif_id_seen';

  /// Backend'den veriyi alır ve LocalNotificationService'e gönderir
  static Future<void> checkAndShowNotifications(
    String baseUrl,
    String token,
  ) async {
    AppLogger.info(
      'ApiNotificationService',
      'Checking backend for notifications...',
    );

    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      final response = await dio.get(
        '$baseUrl/notifications',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode != 200) return;

      final List<dynamic> notifications = response.data as List<dynamic>;
      final prefs = await SharedPreferences.getInstance();
      final lastSeenId = prefs.getInt(_lastNotifKey) ?? 0;

      int maxId = lastSeenId;
      int shown = 0;

      for (final notif in notifications) {
        final int id = (notif['NotificationID'] ?? 0) as int;
        final bool isRead = notif['IsRead'] == true || notif['IsRead'] == 1;

        if (id > lastSeenId && !isRead) {
          await LocalNotificationService.showNotification(notif, id);
          if (id > maxId) maxId = id;
          shown++;
        }
      }

      if (maxId > lastSeenId) {
        await prefs.setInt(_lastNotifKey, maxId);
      }

      AppLogger.event('api_check_complete', {
        'shown': shown,
        'total': notifications.length,
      });
    } catch (e) {
      AppLogger.error('ApiNotificationService.check', e.toString());
    }
  }
}
