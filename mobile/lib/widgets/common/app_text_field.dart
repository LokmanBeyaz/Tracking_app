import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

/// Uygulama genelinde kullanılan standart text field widget'ı.
/// Tema uyumlu, dark/light mode destekli.
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelKey; // lokalizasyon anahtarı (tr())
  final String hintKey;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final IconData? prefixIcon;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  const AppTextField({
    super.key,
    required this.controller,
    required this.labelKey,
    required this.hintKey,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.suffixIcon,
    this.prefixIcon,
    this.textInputAction,
    this.onEditingComplete,
    this.onSubmitted,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inputBg = isDark ? const Color(0xFF1F2937) : const Color(0xFFF9FAFB);
    final inputBorderColor = const Color(0xFFE5E7EB);
    final inputTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final labelColor = isDark ? Colors.white : const Color(0xFF111827);
    final hintColor = isDark
        ? const Color(0xFF6B7280)
        : const Color(0xFF9CA3AF);
    final primaryBlue = const Color(0xFF2563EB);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Label ---
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0, left: 4),
          child: Text(
            labelKey.tr(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: labelColor,
            ),
          ),
        ),
        // --- TextField ---
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          textInputAction: textInputAction,
          onEditingComplete: onEditingComplete,
          onSubmitted: onSubmitted,
          autofocus: autofocus,
          style: TextStyle(color: inputTextColor, fontSize: 15),
          decoration: InputDecoration(
            hintText: hintKey.tr(),
            hintStyle: TextStyle(color: hintColor, fontSize: 14),
            filled: true,
            fillColor: inputBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: isDark
                  ? BorderSide.none
                  : BorderSide(color: inputBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: isDark
                  ? BorderSide.none
                  : BorderSide(color: inputBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryBlue, width: 2),
            ),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: hintColor, size: 20)
                : null,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}
