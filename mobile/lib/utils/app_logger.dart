import 'dart:developer' as dev;

/// Uygulama genelinde kullanılan merkezi log sınıfı.
/// Veri analizi için kullanıcı aksiyonlarını, hataları ve sistem bilgilerini loglar.
/// dart:developer kullanır — harici paket gerektirmez, production'da çalışır.
class AppLogger {
  static const String _tag = 'AppLogger';

  /// Kullanıcı aksiyonu veya önemli uygulama eventi loglar (analiz için)
  static void event(String eventName, [Map<String, dynamic>? params]) {
    final paramsStr = params != null ? ' | params: $params' : '';
    dev.log('[EVENT] $eventName$paramsStr', name: _tag, time: DateTime.now());
  }

  /// Hata durumlarını loglar
  static void error(String context, dynamic error, [StackTrace? stackTrace]) {
    dev.log(
      '[ERROR] $context: $error',
      name: _tag,
      time: DateTime.now(),
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Genel bilgi mesajlarını loglar
  static void info(String context, String message) {
    dev.log('[INFO] $context: $message', name: _tag, time: DateTime.now());
  }

  /// Performans ölçümü için süre loglar (ms cinsinden)
  static void perf(String context, int durationMs) {
    dev.log(
      '[PERF] $context: ${durationMs}ms',
      name: _tag,
      time: DateTime.now(),
    );
  }
}
