import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tracking_app/models/user_model.dart';
import 'package:tracking_app/services/auth_service.dart'; // EKLENDİ

final authServiceProvider = Provider((ref) => AuthService());

class AuthState {
  final bool isLoading;
  final UserModel? user;
  final String? errorMessage;
  final bool isAuthenticated; // EKLENDİ: Giriş yapılmış mı?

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
    _checkSavedSession(); // Başlarken kontrol et
  }

  // 1. HAFIZAYI KONTROL ET (AUTO LOGIN)
  Future<void> _checkSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userName = prefs.getString('user_name');
    final userEmail = prefs.getString('user_email');

    if (token != null && token.isNotEmpty) {
      // Token varsa, state'i güncelle ve içeri al
      state = state.copyWith(
        isAuthenticated: true,
        user: UserModel(
          id: 0, // ID şimdilik önemli değil veya hafızadan da çekilebilir
          fullName: userName ?? 'Kullanıcı',
          email: userEmail ?? '',
          token: token,
        ),
      );
    }
  }

  // 2. GİRİŞ YAP VE KAYDET
  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _authService.login(email, password);
      if (user != null) {
        // Hafızaya Kaydet
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', user.token);
        await prefs.setString('user_name', user.fullName);
        await prefs.setString('user_email', user.email);

        state = state.copyWith(
          isLoading: false,
          user: user,
          isAuthenticated: true,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: "Giriş başarısız",
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  // 3. ÇIKIŞ YAP VE SİL
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Tüm verileri sil
    state = AuthState(isAuthenticated: false);
  }

  // Register kısmı aynı kalabilir...
  Future<bool> register(String name, String email, String password) async {
    // ... (Eski kodun aynısı)
    try {
      await _authService.register(name, email, password);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  // 4. ŞİFREMİ UNUTTUM
  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final success = await _authService.forgotPassword(email);
      state = state.copyWith(isLoading: false);
      return success;
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.replaceFirst('Exception: ', '');
      }
      state = state.copyWith(isLoading: false, errorMessage: errorMsg);
      return false;
    }
  }

  // PROFİL BİLGİLERİNİ GÜNCELLE
  Future<bool> updateProfile(String? fullName, String? newPassword) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final token = state.token;
      if (token == null) {
        throw Exception("Kullanıcı oturumu bulunamadı.");
      }

      await _authService.updateProfile(
        token: token,
        fullName: fullName,
        newPassword: newPassword,
      );

      // Başarılı olursa, local state'deki fullName'i de güncelle (şifre state'de tutulmaz)
      if (fullName != null && fullName.isNotEmpty && state.user != null) {
        final updatedUser = UserModel(
          id: state.user!.id,
          fullName: fullName,
          email: state.user!.email,
          token: state.user!.token,
        );

        state = state.copyWith(user: updatedUser, isLoading: false);

        // Cihaz hafızasındaki (SharedPreferences) ismi de güncelle
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_name', fullName);
      } else {
        state = state.copyWith(isLoading: false);
      }

      return true;
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.replaceFirst('Exception: ', '');
      }
      state = state.copyWith(isLoading: false, errorMessage: errorMsg);
      return false;
    }
  }
}

final authProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthController(authService);
});
