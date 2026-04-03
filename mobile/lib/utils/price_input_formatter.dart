import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Kullanıcının giriş yaptığı fiyatı otomatik olarak 30.000,00 formatına dönüştürür.
class PriceInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat.currency(
    locale: 'tr_TR',
    symbol: '',
    decimalDigits: 2,
  );

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Sadece rakamları al
    String newText = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    
    if (newText.isEmpty) {
       return newValue.copyWith(text: '');
    }

    double value = double.parse(newText) / 100;
    String formatted = _formatter.format(value).trim();

    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
