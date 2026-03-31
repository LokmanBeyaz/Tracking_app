import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

/// Login, Register ve ForgotPassword ekranlarında kullanılan ortak logo + başlık + alt başlık widget'ı.
class AuthHeader extends StatelessWidget {
  final String titleKey;
  final String subtitleKey;
  final double logoHeight;

  const AuthHeader({
    super.key,
    required this.titleKey,
    required this.subtitleKey,
    this.logoHeight = 140,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // --- Logo ---
        Center(
          child: Image.asset(
            isDark
                ? 'assets/images/logo_white1.png'
                : 'assets/images/logo_blue1.png',
            height: logoHeight,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 24),

        // --- Başlık ---
        Center(
          child: Text(
            titleKey.tr(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF111827),
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),

        // --- Alt Başlık ---
        Center(
          child: Text(
            subtitleKey.tr(),
            style: TextStyle(
              fontSize: 14,
              color: isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
