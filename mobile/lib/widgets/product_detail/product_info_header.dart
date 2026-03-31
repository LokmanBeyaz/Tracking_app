import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProductInfoHeader extends StatelessWidget {
  final String productName;
  final String sellerName;

  const ProductInfoHeader({
    super.key,
    required this.productName,
    required this.sellerName,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "ÜRÜN BİLGİSİ",
          style: GoogleFonts.poppins(
            color: const Color(0xFF4E6AFF),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          productName,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.storefront, size: 16, color: Colors.grey),
            const SizedBox(width: 6),
            Text(
              sellerName,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
