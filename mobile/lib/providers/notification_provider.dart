import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/notification_service.dart';
import '../utils/app_logger.dart';
import 'auth_provider.dart';

final notificationServiceProvider = Provider((ref) => NotificationService());

class NotificationState {
  final bool isLoading;
  final List<Map<String, dynamic>> notifications;
  final String? error;
  final bool isPermissionGranted;

  NotificationState({
    this.isLoading = false,
    this.notifications = const [],
    this.error,
    this.isPermissionGranted = false, // Varsayılan false, kontrolle güncellenecek
  });

  int get unreadCount => notifications.where((n) {
        final isRead = n['IsRead'];
        return isRead == false || isRead == 0;
      }).length;

  NotificationState copyWith({
    bool? isLoading,
    List<Map<String, dynamic>>? notifications,
    String? error,
    bool? isPermissionGranted,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
      error: error,
      isPermissionGranted: isPermissionGranted ?? this.isPermissionGranted,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationService _service;
  String? _token;

  NotificationNotifier(this._service, this._token)
      : super(NotificationState()) {
    _init();
  }

  Future<void> _init() async {
    await checkPermissionStatus();
    if (_token != null) {
      fetchNotifications();
    }
  }

  Future<void> checkPermissionStatus() async {
    final status = await Permission.notification.status;
    state = state.copyWith(isPermissionGranted: status.isGranted);
  }

  Future<void> requestNotificationPermission() async {
    PermissionStatus status = await Permission.notification.status;

    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }

    status = await Permission.notification.request();
    state = state.copyWith(isPermissionGranted: status.isGranted);

    if (status.isGranted) {
      AppLogger.info('NotificationProvider', 'Permission granted');
    }
  }

  // Token değiştiğinde provider'ı güncellemek için
  void updateToken(String? newToken) {
    if (_token != newToken) {
      _token = newToken;
      if (_token != null) {
        fetchNotifications();
      } else {
        state = NotificationState(); // Token silinirse state'i sıfırla
      }
    }
  }

  Future<void> fetchNotifications() async {
    final tUrl = _token;
    if (tUrl == null) return;
    final stopwatch = Stopwatch()..start();
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _service.getNotifications(tUrl);
      stopwatch.stop();
      AppLogger.event('notifications_loaded', {'count': data.length});
      AppLogger.perf('fetch_notifications_api', stopwatch.elapsedMilliseconds);
      state = state.copyWith(isLoading: false, notifications: data);
    } catch (e) {
      stopwatch.stop();
      AppLogger.error('fetch_notifications', e.toString());
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    final tUrl = _token;
    if (tUrl == null) return;
    try {
      await _service.markAllAsRead(tUrl);
      AppLogger.event('notifications_mark_all_read');
      final updated = state.notifications.map((n) {
        final newN = Map<String, dynamic>.from(n);
        newN['IsRead'] = true;
        return newN;
      }).toList();
      state = state.copyWith(notifications: updated);
    } catch (e) {
      AppLogger.error('mark_all_read', e.toString());
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteNotification(int id) async {
    final tUrl = _token;
    if (tUrl == null) return;
    try {
      await _service.deleteNotification(tUrl, id);
      AppLogger.event('notification_deleted', {'notificationId': id});
      final updated = state.notifications
          .where((n) => n['NotificationID'] != id)
          .toList();
      state = state.copyWith(notifications: updated);
    } catch (e) {
      AppLogger.error('delete_notification', e.toString());
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> markAsRead(int id) async {
    final token = _token;
    if (token == null) return;

    try {
      // API isteği
      await _service.markAsRead(token, id);
      AppLogger.event('notification_marked_read', {'notificationId': id});

      // Yerel state güncelleme (Okunmamış sayısının anında düşmesi için)
      final updated = state.notifications.map((n) {
        if (n['NotificationID'] == id) {
          final newN = Map<String, dynamic>.from(n);
          newN['IsRead'] = true;
          return newN;
        }
        return n;
      }).toList();

      state = state.copyWith(notifications: updated);
    } catch (e) {
      AppLogger.error('mark_as_read', e.toString());
      // Hata durumunda state'i bozma, sadece logla (veya kullanıcıya göster)
    }
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
      final service = ref.watch(notificationServiceProvider);
      final token = ref.watch(authProvider).token;

      final notifier = NotificationNotifier(service, token);

      // Riverpod ref.listen ile token değişimlerini anlık yakalayalım
      ref.listen(authProvider.select((value) => value.token), (previous, next) {
        notifier.updateToken(next);
      });

      return notifier;
    });
