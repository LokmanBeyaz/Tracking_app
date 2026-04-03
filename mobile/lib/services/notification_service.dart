import 'package:dio/dio.dart';
import '../core/api_constants.dart';

class NotificationService {
  final Dio _dio = Dio();

  Future<List<Map<String, dynamic>>> getNotifications(String token) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/notifications',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      throw Exception('Bildirimler yüklenemedi: $e');
    }
  }

  Future<void> markAllAsRead(String token) async {
    try {
      await _dio.put(
        '${ApiConstants.baseUrl}/notifications/read-all',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (e) {
      throw Exception('Bildirimler okundu işaretlenemedi: $e');
    }
  }

  Future<void> deleteNotification(String token, int id) async {
    try {
      await _dio.delete(
        '${ApiConstants.baseUrl}/notifications/$id',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (e) {
      throw Exception('Bildirim silinemedi: $e');
    }
  }

  Future<void> markAsRead(String token, int id) async {
    try {
      await _dio.put(
        '${ApiConstants.baseUrl}/notifications/$id/read',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (e) {
      throw Exception('Bildirim okundu işaretlenemedi: $e');
    }
  }
}
