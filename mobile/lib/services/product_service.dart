import 'package:dio/dio.dart';
import 'package:tracking_app/core/api_constants.dart';
import 'package:tracking_app/models/product_model.dart';

class ProductService {
  final Dio _dio = Dio();

  // Ürünleri Getir
  Future<List<ProductModel>> getMyList(String token) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/products/my-list',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          }, // Token olmazsa hata alırız
        ),
      );

      if (response.statusCode == 200) {
        final List data = response.data;
        return data.map((e) => ProductModel.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Ürünler yüklenirken hata oluştu: $e');
    }
  }

  // Tekil Ürün Getir
  Future<ProductModel> getProductDetail(String token, int productId) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/products/$productId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.statusCode == 200) {
        return ProductModel.fromJson(response.data);
      }
      throw Exception('Ürün bulunamadı.');
    } catch (e) {
      throw Exception('Ürün detayı yüklenemedi: $e');
    }
  }

  // Yeni Ürün Takip Et
  // --- ÜRÜN TAKİBİ BAŞLAT ---
  // Artık sadece true/false değil, hata varsa "hata mesajını", başarılıysa "SUCCESS" dönüyor.
  Future<String> trackProduct(
    String token,
    String productUrl,
    double targetPrice,
  ) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.baseUrl}/products/track', // Kendi api yoluna göre kontrol et
        data: {'productUrl': productUrl, 'targetPrice': targetPrice},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      // İşlem başarılıysa SUCCESS kelimesini döndür
      if (response.statusCode == 201 || response.statusCode == 200) {
        return "SUCCESS";
      }
      return "Bir hata oluştu.";
    } on DioException catch (e) {
      // BÜYÜK DEĞİŞİKLİK BURADA: Backend'den gelen özel mesajı yakala!
      if (e.response != null && e.response?.data != null) {
        final backendMessage = e.response?.data['message'];
        if (backendMessage != null) {
          // "Bu ürünü zaten takip ediyorsunuz." mesajı tam olarak buradan yakalanır
          return backendMessage;
        }
      }
      return "Sunucuya ulaşılamadı. Bağlantınızı kontrol edin.";
    } catch (e) {
      return "Bilinmeyen bir hata oluştu.";
    }
  }

  // Hedef Fiyat Güncelle
  Future<bool> updateTargetPrice(
    String token,
    int trackId,
    double newPrice,
  ) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.baseUrl}/products/$trackId/target-price',
        data: {'targetPrice': newPrice},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Fiyat güncellenemedi.');
    }
  }

  // Takibi Durdur (Sil)
  Future<bool> deleteProduct(String token, int trackId) async {
    try {
      final response = await _dio.delete(
        '${ApiConstants.baseUrl}/products/$trackId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Ürün silinemedi.');
    }
  }

  // Ürün Geçmişini Getir
  Future<List<Map<String, dynamic>>> getPriceHistory(
    String token,
    int productId,
  ) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/products/$productId/history',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
