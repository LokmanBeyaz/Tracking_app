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
      } else {
        throw Exception(response.data['message'] ?? 'İşlem başarısız');
      }
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        throw Exception(e.response!.data['message'] ?? 'İşlem başarısız');
      }
      throw Exception('Bağlantı hatası oluştu');
    }
  }
}
