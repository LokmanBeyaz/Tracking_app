import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart'; // Sayfa geçişleri için
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';

class AnalysisScreen extends ConsumerWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productState = ref.watch(productProvider);
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // --- İSTATİSTİK HESAPLAMALARI ---
    double totalSavings = 0;
    double maxDropPercent = 0;

    // Sadece hedef fiyatın altına düşen (Fırsat olan) ürünleri filtrele
    final opportunities = productState.products
        .where((p) => p.currentPrice < p.targetPrice)
        .toList();

    for (var p in opportunities) {
      totalSavings += (p.targetPrice - p.currentPrice);

      // En çok düşen yüzdesini bulma
      double dropPercent =
          ((p.targetPrice - p.currentPrice) / p.targetPrice) * 100;
      if (dropPercent > maxDropPercent) {
        maxDropPercent = dropPercent;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Analiz",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          // BİLDİRİM BUTONU
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "GENEL ÖZET",
              style: GoogleFonts.poppins(
                color: Colors.grey,
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // --- 1. BÜYÜK TASARRUF KARTI ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4E6AFF), Color(0xFF3A50D8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4E6AFF).withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    "Toplam Tasarruf",
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currencyFormat.format(totalSavings),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "${opportunities.length} Ürün hedefe ulaştı",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- 2. İSTATİSTİK KUTULARI ---
            Row(
              children: [
                Expanded(
                  child: _buildStatBox(
                    context: context,
                    icon: Icons.arrow_downward,
                    iconColor: const Color(0xFF2ECC71),
                    title: "En Çok Düşen",
                    value: "%${maxDropPercent.toStringAsFixed(0)}",
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatBox(
                    context: context,
                    icon: Icons.monetization_on_outlined,
                    iconColor: const Color(0xFF4E6AFF),
                    title: "Son Tasarruf",
                    value: currencyFormat.format(
                      opportunities.isNotEmpty
                          ? (opportunities.first.targetPrice -
                                opportunities.first.currentPrice)
                          : 0,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // --- 3. FIRSATLAR LİSTESİ BAŞLIĞI ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Fırsatlar",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // Gereksiz "Tümünü Gör" kaldırıldı
              ],
            ),
            const SizedBox(height: 16),

            // Sadece hedef fiyatın altına inmiş ürünleri listele
            if (opportunities.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.local_offer_outlined,
                        size: 64,
                        color: Colors.grey.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Şu an indirimde olan ürün yok.",
                        style: GoogleFonts.poppins(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: opportunities.length,
                itemBuilder: (context, index) {
                  return ProductCard(product: opportunities[index]);
                },
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // İstatistik kutusu yardımcı widget'ı
  Widget _buildStatBox({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDarkMode
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
