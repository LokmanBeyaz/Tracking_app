class ApiConstants {
  const ApiConstants._();

  /// Override at build/run time with:
  /// `flutter run --dart-define=API_BASE_URL=http://localhost:3000/api`
  /// Defaults to Android Emulator host loopback (`10.0.2.2`).
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  );

  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  static const String profileEndpoint = '/auth/profile';
  static const String fcmTokenEndpoint = '/products/fcm-token';
}
