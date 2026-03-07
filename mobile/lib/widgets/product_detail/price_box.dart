import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PriceBox extends StatelessWidget {
  final String title;
  final String price;
  final bool isPrimary;

  const PriceBox({
    super.key,
    required this.title,
    required this.price,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: isPrimary
            ? const Color(0xFF4E6AFF)
            : (isDarkMode ? const Color(0xFF1E1E1E) : const Color(0xFFF5F7FA)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isPrimary ? Colors.white70 : Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            price,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isPrimary
                  ? Colors.white
                  : (isDarkMode ? Colors.white : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
