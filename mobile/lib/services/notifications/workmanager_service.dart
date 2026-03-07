import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import '../../utils/app_logger.dart';
import 'api_notification_service.dart';

// ─── WorkManager Callback — Top-Level Fonksiyon (zorunlu) ─────────────────────
/// workmanager her arka plan görevi tetiklendiğinde bu fonksiyon çalışır.
/// Main isolate'in dışında çalışır, top-level olmalı.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    AppLogger.info('WorkManager', 'Task triggered: $taskName');

    if (taskName == WorkmanagerService.taskName) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      final baseUrl = prefs.getString('base_url') ?? 'http://10.0.2.2:3000/api';

      if (token == null || token.isEmpty) {
        AppLogger.info('WorkManager', 'No token, skipping');
        return true;
      }

      await ApiNotificationService.checkAndShowNotifications(baseUrl, token);
    }
    return true;
  });
}

/// Uygulama arka plandayken veya kapalıyken çalışacak WorkManager görevlerini yönetir.
class WorkmanagerService {
  WorkmanagerService._();

  static const String taskName = 'checkPriceAlerts';
  static const String _uniqueTaskName = 'price_alert_periodic';

  /// Servisi başlatır — main.dart'ta bir kez çağrılır.
  static Future<void> initialize() async {
    AppLogger.info('WorkmanagerService', 'Initializing...');

    // ignore: deprecated_member_use
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);

    AppLogger.info('WorkmanagerService', 'Initialized');
  }

  /// Kullanıcı giriş yaptığında çağrılır — periyodik görevi başlatır.
  static Future<void> startPeriodicCheck({int intervalMinutes = 15}) async {
    await Workmanager().registerPeriodicTask(
      _uniqueTaskName,
      taskName,
      frequency: Duration(minutes: intervalMinutes),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
    AppLogger.info(
      'WorkmanagerService',
      'Periodic check started: every ${intervalMinutes}min',
    );
  }

  /// Kullanıcı çıkış yaptığında çağrılır — periyodik görevi durdurur.
  static Future<void> stopPeriodicCheck() async {
    await Workmanager().cancelByUniqueName(_uniqueTaskName);
    AppLogger.info('WorkmanagerService', 'Periodic check stopped');
  }
}
