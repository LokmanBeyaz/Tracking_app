import 'package:flutter/material.dart';

/// Responsive tasarım için yardımcı sınıf.
/// MediaQuery tabanlı — tüm Android ve iOS cihaz boyutlarına uyumlu.
class AppSizes {
  AppSizes._();

  // Ekran boyutu kırılım noktaları (dp)
  static const double _small = 360;
  static const double _medium = 400;

  /// Cihaz genişliğini döndürür
  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  /// Cihaz yüksekliğini döndürür
  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  /// Küçük ekranlarda sıkışma olmaması için adaptif yatay padding
  /// Küçük (< 360): 16dp | Orta (360-400): 20dp | Büyük (> 400): 24dp
  static double horizontalPadding(BuildContext context) {
    final w = screenWidth(context);
    if (w < _small) return 16.0;
    if (w < _medium) return 20.0;
    return 24.0;
  }

  /// Adaptif logo yüksekliği
  /// Küçük: 110 | Orta: 130 | Büyük: 150
  static double logoHeight(BuildContext context) {
    final w = screenWidth(context);
    if (w < _small) return 110.0;
    if (w < _medium) return 130.0;
    return 150.0;
  }

  /// Adaptif dikey boşluk — küçük ekranlarda daha sıkı
  static double verticalGap(BuildContext context, {double base = 24.0}) {
    final w = screenWidth(context);
    if (w < _small) return base * 0.7;
    if (w < _medium) return base * 0.85;
    return base;
  }

  /// Adaptif font boyutu — ekran boyutuna göre ölçeklenir
  static double fontSize(BuildContext context, {double base = 16.0}) {
    final w = screenWidth(context);
    if (w < _small) return base * 0.9;
    return base;
  }
}
