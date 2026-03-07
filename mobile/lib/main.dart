import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'core/app_theme.dart';
import 'core/app_router.dart';
import 'core/localization_config.dart';
import 'utils/app_logger.dart';
import 'services/notifications/local_notification_service.dart';
import 'services/notifications/workmanager_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // Yatay modu kapat — sadece dikey (portrait) mod izin ver
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Bildirim servislerini başlat
  await LocalNotificationService.initialize();
  await WorkmanagerService.initialize();

  AppLogger.info('App', 'Product Price Tracking başlatılıyor...');

  runApp(const LocalizationConfig(child: ProviderScope(child: MyApp())));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Product Price Tracking',
      debugShowCheckedModeBanner: false,

      // --- DİL AYARLARI ---
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,

      // --- TEMA AYARLARI ---
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // --- ROUTER AYARLARI ---
      routerConfig: router,
    );
  }
}
