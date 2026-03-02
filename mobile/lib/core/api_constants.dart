class ApiConstants {
  // Android Emulator için 10.0.2.2, Gerçek cihaz için bilgisayarının IP'si (örn: 192.168.1.35)
  // iOS Simülatör için localhost

  static const String baseUrl = 'http://10.0.2.2:3000/api';
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
}
