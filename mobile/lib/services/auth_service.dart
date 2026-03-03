import 'package:dio/dio.dart';
import '../core/api_constants.dart';
import '../models/user_model.dart'; // Yeni modeli ekle

class AuthService {
  final Dio _dio = Dio();

  // GÜNCELLENDİ: Artık String değil UserModel döndürüyor
  Future<UserModel?> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}', // '/auth/login'
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['token'];
        final userData = data['user']; // Backend'den gelen user bilgisi

        // Modeli oluştur ve döndür
        return UserModel.fromJson(userData, token);
      }
      return null;
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Giriş başarısız');
    }
  }

  // Kayıt ol kısmı aynı kalabilir, çünkü orada sadece "Başarılı mı?" diye bakıyoruz.
  Future<bool> register(String fullName, String email, String password) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.registerEndpoint}',
        data: {
          'fullName': fullName, // Backend bu isimle bekliyor
          'email': email,
          'password': password,
        },
      );
      return response.statusCode == 201;
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Kayıt başarısız');
    }
  }

  // ŞİFREMİ UNUTTUM
  Future<bool> forgotPassword(String email) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.forgotPasswordEndpoint}',
        data: {'email': email},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }
      return false;
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final message =
            e.response!.data['message'] ?? 'Bilinmeyen bir hata oluştu.';

        if (statusCode == 404) {
          throw Exception('Bu e-posta adresine kayıtlı bir hesap bulunamadı.');
        } else if (statusCode == 429) {
          throw Exception(
            'Günlük şifre sıfırlama limitine ulaştınız. Lütfen yarın tekrar deneyin.',
          );
        } else {
          throw Exception(message);
        }
      }
      throw Exception('Bağlantı hatası oluştu. Sunucuya ulaşılamıyor.');
    } catch (e) {
      throw Exception('Beklenmedik bir hata oluştu: $e');
    }
  }

  // Profil Güncelleme
  Future<void> updateProfile({
    required String token,
    String? fullName,
    String? newPassword,
  }) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.baseUrl}/auth/profile',
        data: {
          if (fullName != null && fullName.isNotEmpty) 'fullName': fullName,
          if (newPassword != null && newPassword.isNotEmpty)
            'newPassword': newPassword,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return; // İşlem başarılı
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final message = e.response?.data['message'] ?? 'Güncelleme hatası.';
        throw Exception(message);
      }
      throw Exception('Bağlantı hatası oluştu. Sunucuya ulaşılamıyor.');
    } catch (e) {
      throw Exception('Beklenmedik bir hata oluştu: $e');
    }
  }
}
