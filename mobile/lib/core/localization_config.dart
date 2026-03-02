import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class LocalizationConfig extends StatelessWidget {
  final Widget child;

  const LocalizationConfig({super.key, required this.child});

  // Ayarlar
  static const String path = 'assets/lang';
  static const List<Locale> supportedLocales = [
    Locale('tr'),
    Locale('en'),
  ];
  static const Locale fallbackLocale = Locale('tr');

  @override
  Widget build(BuildContext context) {
    return EasyLocalization(
      supportedLocales: supportedLocales,
      path: path,
      fallbackLocale: fallbackLocale,
      child: child,
    );
  }
}