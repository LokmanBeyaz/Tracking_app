import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracking_app/providers/auth_provider.dart';
import 'package:tracking_app/screens/login_screen.dart';
import 'package:tracking_app/screens/main_screen.dart';
import 'package:tracking_app/screens/notification_screen.dart';
import 'package:tracking_app/screens/register_screen.dart';
import 'package:tracking_app/screens/product_detail_screen.dart';
import 'package:tracking_app/screens/forgot_password_screen.dart';
import 'package:tracking_app/screens/password_reset_success_screen.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:tracking_app/utils/app_logger.dart';
import 'package:tracking_app/services/notifications/local_notification_service.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: LocalNotificationService.navigatorKey,
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(
      ref.watch(authProvider.notifier).stream,
    ),

    redirect: (context, state) {
      final isLoggedIn = ref.read(authProvider).isAuthenticated;
      final isLoggingIn = state.uri.toString() == '/login';
      final isRegistering = state.uri.toString() == '/register';

      if (isLoggedIn && (isLoggingIn || isRegistering)) {
        AppLogger.info('Router', 'Authenticated user redirected to /home');
        return '/home';
      }

      final isAuthRoute =
          isLoggingIn ||
          isRegistering ||
          state.uri.toString() == '/forgot-password' ||
          state.uri.toString() == '/reset-success';

      if (!isLoggedIn && !isAuthRoute) {
        AppLogger.info('Router', 'Unauthenticated user redirected to /login');
        return '/login';
      }

      return null;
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
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationScreen(),
      ),

      // Ürün detay: extra ile ProductModel nesnesi ile geçiş (notification_screen, home_screen)
      GoRoute(
        path: '/product-detail',
        builder: (context, state) {
          final product = state.extra as ProductModel;
          return ProductDetailScreen(product: product);
        },
      ),

      // Ürün detay: productId parametresi ile geçiş (push bildirim tıklamasında)
      GoRoute(
        path: '/product-detail/:productId',
        builder: (context, state) {
          final productId = state.pathParameters['productId'] ?? '';
          AppLogger.event('navigate_to_product_from_notification', {
            'productId': productId,
          });
          // extra ile ProductModel geldiyse kullan, yoksa placeholder oluştur
          final product =
              state.extra as ProductModel? ??
              ProductModel(
                trackId: int.tryParse(productId) ?? 0,
                productId: int.tryParse(productId) ?? 0,
                productName: 'Yükleniyor...',
                sellerName: '...',
                productUrl: '',
                imageUrl: '',
                imageUrls: const [],
                currentPrice: 0,
                targetPrice: 0,
                status: 'Tracking',
              );
          return ProductDetailScreen(product: product);
        },
      ),
    ],
  );
});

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
