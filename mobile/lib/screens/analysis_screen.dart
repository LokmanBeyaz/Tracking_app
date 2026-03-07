import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/analysis/savings_stat_card.dart';
import '../widgets/analysis/stat_box.dart';

class AnalysisScreen extends ConsumerWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productState = ref.watch(productProvider);
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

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
            SavingsStatCard(
              totalSavingsFormatted: currencyFormat.format(totalSavings),
              opportunitiesCount: opportunities.length,
            ),
            const SizedBox(height: 24),

            // --- 2. İSTATİSTİK KUTULARI ---
            Row(
              children: [
                Expanded(
                  child: StatBox(
                    icon: Icons.arrow_downward,
                    iconColor: const Color(0xFF2ECC71),
                    title: "En Çok Düşen",
                    value: "%${maxDropPercent.toStringAsFixed(0)}",
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StatBox(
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
                        color: Colors.grey.withValues(alpha: 0.3),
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
}
