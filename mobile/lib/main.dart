import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'core/app_theme.dart';
import 'core/app_router.dart'; // Router sınıfımız
import 'core/localization_config.dart'; // Localization sınıfımız

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    // Kendi yazdığımız LocalizationConfig sınıfı ile sarmaladık
    const LocalizationConfig(child: ProviderScope(child: MyApp())),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider); // Router'ı provider'dan al
    return MaterialApp.router(
      title: 'Fiyat Takip',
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
      // Oluşturduğumuz AppRouter sınıfındaki static değişkeni kullanıyoruz
      routerConfig: router,
    );
  }
}
