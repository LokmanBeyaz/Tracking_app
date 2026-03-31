import 'package:intl/intl.dart';

class DateUtilsHelper {
  static String formatRelativeTime(DateTime? date) {
    if (date == null) return 'Henüz taranmadı';
    
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inSeconds < 60) {
      return 'Az önce güncellendi';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} dk önce güncellendi';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} saat önce güncellendi';
    } else {
      return DateFormat('dd.MM.yyyy HH:mm').format(date);
    }
  }

  static bool isStale(DateTime? date) {
    if (date == null) return true;
    final now = DateTime.now();
    return now.difference(date).inHours >= 24;
  }
}
