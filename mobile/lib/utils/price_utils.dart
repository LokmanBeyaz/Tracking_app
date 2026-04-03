import 'package:intl/intl.dart';

class PriceUtils {
  /// Türkçe formatındaki fiyat stringini (örn: "39.490,50") double tipine çevirir.
  static double? parseTurkishPrice(String? value) {
    if (value == null || value.isEmpty) return null;

    try {
      String cleanValue = value.trim();

      // Eğer virgül varsa, kesinlikle Türkçe formatındadır: 39.490,50
      if (cleanValue.contains(',')) {
        cleanValue = cleanValue.replaceAll('.', ''); // Binlik noktaları sil
        cleanValue = cleanValue.replaceAll(',', '.'); // Virgülü noktaya çevir
      } else {
        // Virgül yoksa ama nokta varsa: 39490.50 (Standart) VEYA 39.490 (Türkçe binlik)
        // Eğer sadece bir nokta varsa ve noktadan sonra 1 veya 2 rakam varsa ondalık sayalım.
        // Örn: 15.5 -> 15.5, 15.50 -> 15.50, ama 15.500 -> 15500
        int dotIndex = cleanValue.lastIndexOf('.');
        if (dotIndex != -1) {
          int digitsAfterDot = cleanValue.length - dotIndex - 1;
          if (digitsAfterDot > 2) {
            // Binlik ayırıcıdır: 39.490 -> 39490
            cleanValue = cleanValue.replaceAll('.', '');
          }
          // Aksi halde (1 veya 2 basamak) olduğu gibi bırak (Standart ondalık)
        }
      }

      return double.tryParse(cleanValue);
    } catch (e) {
      return null;
    }
  }

  /// Double değeri Türkçe para birimi formatında stringe çevirir (Örn: 1.234,50 ₺).
  static String formatPrice(double price) {
    // tr_TR locale'i binlik ayırıcı olarak '.' ve ondalık ayırıcı olarak ',' kullanır.
    // custom pattern ile tam istenen "0,00 ₺" formatını garanti ediyoruz.
    final formatter = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '₺',
      decimalDigits: 2,
      customPattern: '#,##0.00 ¤',
    );
    return formatter.format(price);
  }
}
