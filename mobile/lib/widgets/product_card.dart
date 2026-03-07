import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart'; // YENİ EKLENDİ: Sayfa geçişi için gerekli
import '../models/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    // İndirim var mı?
    final isDiscount = product.currentPrice < product.targetPrice;

    // YENİ EKLENDİ: Tüm kartı tıklanabilir yapmak için GestureDetector ile sardık
    return GestureDetector(
      onTap: () {
        // Karta tıklandığında detay sayfasına git ve bu ürünün verilerini (extra) gönder
        context.push('/product-detail', extra: product);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          // Sadece Light modda gölge olsun, Dark modda düz renk
          boxShadow: isDarkMode
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          children: [
            // 1. RESİM ALANI (Kare ve Köşeleri Yuvarlak)
            // 1. RESİM ALANI (Kare ve Köşeleri Yuvarlak)
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.black54 : Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
              ),
              // YENİ EKLENEN KISIM: Güvenli Resim Yükleme
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  product.imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Resim yüklenemezse veya internet yoksa çökmek yerine ikon göster
                    return const Icon(
                      Icons.image_not_supported,
                      color: Colors.grey,
                    );
                  },
                ),
              ),
            ),

            const SizedBox(width: 16),

            // 2. ORTA BİLGİ ALANI
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currencyFormat.format(product.currentPrice),
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4E6AFF), // Mavi Fiyat
                    ),
                  ),
                ],
              ),
            ),

            // 3. SAĞ TARAF (DURUM BUTONU)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDiscount
                    ? const Color(0xFF2ECC71).withValues(alpha: 0.15)
                    : Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  if (isDiscount)
                    const Icon(
                      Icons.arrow_downward,
                      size: 14,
                      color: Color(0xFF2ECC71),
                    ),
                  const SizedBox(width: 4),
                  Text(
                    isDiscount ? "Düştü" : "Sabit",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDiscount ? const Color(0xFF2ECC71) : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
