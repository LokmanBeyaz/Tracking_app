import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tracking_app/models/user_model.dart';
import 'package:tracking_app/services/auth_service.dart';
import 'package:tracking_app/utils/app_logger.dart';
import 'package:tracking_app/services/notifications/workmanager_service.dart';

final authServiceProvider = Provider((ref) => AuthService());

class AuthState {
  final bool isLoading;
  final UserModel? user;
  final String? errorMessage;
  final bool isAuthenticated;

  AuthState({
    this.isLoading = false,
    this.user,
    this.errorMessage,
    this.isAuthenticated = false,
  });

  String? get token => user?.token;

  AuthState copyWith({
    bool? isLoading,
    UserModel? user,
    String? errorMessage,
    bool? isAuthenticated,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      errorMessage: errorMessage,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthController(this._authService) : super(AuthState()) {
    _checkSavedSession();
  }

  Future<void> _checkSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userName = prefs.getString('user_name');
    final userEmail = prefs.getString('user_email');

    if (token != null && token.isNotEmpty) {
      AppLogger.info('AuthController', 'Saved session found for: $userEmail');
      state = state.copyWith(
        isAuthenticated: true,
        user: UserModel(
          id: 0,
          fullName: userName ?? 'Kullanıcı',
          email: userEmail ?? '',
          token: token,
        ),
      );
      // Kayıtlı oturum varsa arka plan görevini başlat
      WorkmanagerService.startPeriodicCheck();
    } else {
      AppLogger.info('AuthController', 'No saved session found');
    }
  }

  Future<bool> login(String email, String password) async {
    final stopwatch = Stopwatch()..start();
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _authService.login(email, password);
      stopwatch.stop();

      if (user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', user.token);
        await prefs.setString('user_name', user.fullName);
        await prefs.setString('user_email', user.email);

        AppLogger.event('login_success', {'email': email});
        AppLogger.perf('login_api', stopwatch.elapsedMilliseconds);

        // Periyodik fiyat kontrolü görevini başlat
        await WorkmanagerService.startPeriodicCheck();

        state = state.copyWith(
          isLoading: false,
          user: user,
          isAuthenticated: true,
        );
        return true;
      } else {
        AppLogger.error('login', 'Login failed — user null response');
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Giriş başarısız',
        );
        return false;
      }
    } catch (e) {
      stopwatch.stop();
      AppLogger.error('login', e.toString());
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    AppLogger.event('logout', {'email': state.user?.email});

    // Periyodik kontrolü durdur
    await WorkmanagerService.stopPeriodicCheck();

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    state = AuthState(isAuthenticated: false);
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    // 1. Boş alan kontrolü
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      state = state.copyWith(errorMessage: 'register.empty_fields_error'.tr());
      return false;
    }

    // 2. E-posta format kontrolü
    if (!email.contains('@') || !email.contains('.')) {
      state = state.copyWith(errorMessage: 'register.invalid_email'.tr());
      return false;
    }

    // 3. Şifre uzunluk kontrolü
    if (password.length < 6) {
      state = state.copyWith(
        errorMessage: 'register.password_length_error'.tr(),
      );
      return false;
    }

    // 4. Şifre eşleşme kontrolü
    if (password != confirmPassword) {
      state = state.copyWith(
        errorMessage: 'register.password_match_error'.tr(),
      );
      return false;
    }

    final stopwatch = Stopwatch()..start();
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _authService.register(name, email, password);
      stopwatch.stop();
      AppLogger.event('register_success', {'email': email});
      AppLogger.perf('register_api', stopwatch.elapsedMilliseconds);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      stopwatch.stop();
      AppLogger.error('register', e.toString());
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final success = await _authService.forgotPassword(email);
      state = state.copyWith(isLoading: false);
      if (success) {
        AppLogger.event('forgot_password_email_sent', {'email': email});
      }
      return success;
    } catch (e) {
      String errorMsg = e.toString().replaceFirst('Exception: ', '');
      AppLogger.error('forgot_password', errorMsg);
      state = state.copyWith(isLoading: false, errorMessage: errorMsg);
      return false;
    }
  }

  Future<bool> updateProfile(String? fullName, String? newPassword) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final token = state.token;
      if (token == null) throw Exception('Kullanıcı oturumu bulunamadı.');

      await _authService.updateProfile(
        token: token,
        fullName: fullName,
        newPassword: newPassword,
      );

      AppLogger.event('profile_updated', {
        'name_changed': fullName != null,
        'password_changed': newPassword != null,
      });

      if (fullName != null && fullName.isNotEmpty && state.user != null) {
        final updatedUser = UserModel(
          id: state.user!.id,
          fullName: fullName,
          email: state.user!.email,
          token: state.user!.token,
        );
        state = state.copyWith(user: updatedUser, isLoading: false);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_name', fullName);
      } else {
        state = state.copyWith(isLoading: false);
      }
      return true;
    } catch (e) {
      String errorMsg = e.toString().replaceFirst('Exception: ', '');
      AppLogger.error('update_profile', errorMsg);
      state = state.copyWith(isLoading: false, errorMessage: errorMsg);
      return false;
    }
  }
}

final authProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthController(authService);
});
