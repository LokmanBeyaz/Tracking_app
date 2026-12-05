import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/app_theme.dart';
import 'core/app_router.dart';
import 'core/localization_config.dart';
import 'utils/app_logger.dart';
import 'services/notifications/local_notification_service.dart';
import 'services/notifications/workmanager_service.dart';
import 'services/notifications/fcm_service.dart';
import 'core/api_constants.dart';
import 'package:dio/dio.dart';

import 'providers/notification_provider.dart';
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // Initialize Firebase only when real platform credentials are configured
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e, st) {
      AppLogger.error('Firebase', e, st);
    }
  } else {
    AppLogger.info(
      'Firebase',
      'Skipping Firebase init: placeholder options detected. Run flutterfire configure.',
    );
  }

  // Yatay modu kapat
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Yerel bildirim ve workmanager
  await LocalNotificationService.initialize();
  await WorkmanagerService.initialize();

  AppLogger.info('App', 'Product Price Tracking başlatılıyor...');

  runApp(ProviderScope(child: LocalizationConfig(child: const MyApp())));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initFcm();
  }

  /// FCM token'ı al ve backend'e kaydet
  Future<void> _initFcm() async {
    if (!DefaultFirebaseOptions.isConfigured) return;
    final authState = ref.read(authProvider);
    if (!authState.isAuthenticated || authState.token == null) return;
    await FcmService.instance.initialize(
      onTokenReceived: (token) async {
        try {
          await Dio().put(
            '${ApiConstants.baseUrl}${ApiConstants.fcmTokenEndpoint}',
            data: {'fcmToken': token},
            options: Options(
              headers: {'Authorization': 'Bearer ${authState.token}'},
            ),
          );
        } catch (e, st) {
          AppLogger.error('FCM', e, st);
        }
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Uygulama öne geldiğinde bildirimleri yenile
    if (state == AppLifecycleState.resumed) {
      final isLoggedIn = ref.read(authProvider).isAuthenticated;
      if (isLoggedIn) {
        AppLogger.info('App', 'App resumed, refreshing notifications...');
        ref.read(notificationProvider.notifier).fetchNotifications();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Product Price Tracking',
      debugShowCheckedModeBanner: false,

      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      routerConfig: router,
    );
  }
}
