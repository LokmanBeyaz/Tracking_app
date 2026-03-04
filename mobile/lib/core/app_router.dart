import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracking_app/providers/auth_provider.dart';
import 'package:tracking_app/screens/home_screen.dart';
import 'package:tracking_app/screens/login_screen.dart';
import 'package:tracking_app/screens/main_screen.dart';
import 'package:tracking_app/screens/notification_screen.dart';
import 'package:tracking_app/screens/register_screen.dart';
// YENİ EKLENEN İMPORTLAR
import 'package:tracking_app/screens/product_detail_screen.dart';
import 'package:tracking_app/screens/forgot_password_screen.dart';
import 'package:tracking_app/screens/password_reset_success_screen.dart';
import 'package:tracking_app/models/product_model.dart';

// Provider ile Router'ı sarmalıyoruz ki state değişimini dinlesin
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    // Eğer giriş yapıldıysa /home, yapılmadıysa /login
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(
      ref.watch(authProvider.notifier).stream,
    ), // State değişince router tetiklenir

    redirect: (context, state) {
      // ref.read ile sadece auth durumunu okuyoruz, böylece router yeniden build edilmiyor
      final isLoggedIn = ref.read(authProvider).isAuthenticated;
      final isLoggingIn = state.uri.toString() == '/login';
      final isRegistering = state.uri.toString() == '/register';

      // Eğer giriş yaptıysa ve hala login/register sayfasındaysa -> Home'a gönder
      if (isLoggedIn && (isLoggingIn || isRegistering)) {
        return '/home';
      }

      // Eğer giriş YAPMAMIŞSA ve açık olmaması gereken şifreli sayfalardaysa -> login'e gönder
      final isAuthRoute =
          isLoggingIn ||
          isRegistering ||
          state.uri.toString() == '/forgot-password' ||
          state.uri.toString() == '/reset-success';
      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      return null; // Değişiklik yapma
    },

    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-success',
        builder: (context, state) => const PasswordResetSuccessScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const MainScreen()),

      // YENİ EKLENEN ROTA: ÜRÜN DETAY SAYFASI
      GoRoute(
        path: '/product-detail',
        builder: (context, state) {
          // Sayfalar arası geçerken gönderdiğimiz 'extra' verisini ProductModel olarak yakalıyoruz
          final product = state.extra as ProductModel;
          return ProductDetailScreen(product: product);
        },
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationScreen(),
      ),
    ],
  );
});

// Stream dinleyicisi için yardımcı sınıf (GoRouter refreshListenable için)
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }
  late final StreamSubscription<dynamic> _subscription;
  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
