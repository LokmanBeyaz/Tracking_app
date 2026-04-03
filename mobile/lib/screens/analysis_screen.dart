import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';

import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/analysis/savings_stat_card.dart';
import '../widgets/analysis/stat_box.dart';
import '../widgets/analysis/analysis_chart_card.dart';
import '../widgets/analysis/platform_stat_item.dart';
import '../core/app_theme.dart';
import '../core/app_responsive.dart';
import '../utils/price_utils.dart';

class AnalysisScreen extends ConsumerWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productState = ref.watch(productProvider);

    // --- VERİ ANALİZİ ---
    final allProducts = productState.products;
    final opportunities = allProducts.where((p) => p.currentPrice < p.targetPrice).toList();
    final trackingOnly = allProducts.where((p) => p.currentPrice >= p.targetPrice).toList();

    double totalSavings = 0;
    double maxDropPercent = 0;
    
    for (var p in opportunities) {
      totalSavings += (p.targetPrice - p.currentPrice);
      double dropPercent = ((p.targetPrice - p.currentPrice) / p.targetPrice) * 100;
      if (dropPercent > maxDropPercent) maxDropPercent = dropPercent;
    }

    // Platform gruplama
    final platformMap = <String, int>{};
    for (var p in allProducts) {
      final site = p.sellerName;
      platformMap[site] = (platformMap[site] ?? 0) + 1;
    }

    // Sıralı platform listesi
    final sortedPlatforms = platformMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "analysis.title".tr(),
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppTheme.paddingM, vertical: AppTheme.paddingS),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. GENEL ÖZET KARTI ---
            SavingsStatCard(
              totalSavingsFormatted: PriceUtils.formatPrice(totalSavings),
              opportunitiesCount: opportunities.length,
            ),
            SizedBox(height: AppTheme.paddingL),

            // --- 2. İKİLİ STATBOX ---
            Row(
              children: [
                Expanded(
                  child: StatBox(
                    icon: Icons.track_changes_outlined,
                    iconColor: AppTheme.primaryBlue,
                    title: "analysis.total_tracking".tr(),
                    value: "${allProducts.length}",
                  ),
                ),
                SizedBox(width: AppTheme.paddingM),
                Expanded(
                  child: StatBox(
                    icon: Icons.trending_down_rounded,
                    iconColor: AppTheme.secondaryGreen,
                    title: "analysis.max_drop".tr(),
                    value: "%${maxDropPercent.toStringAsFixed(0)}",
                  ),
                ),
              ],
            ),
            SizedBox(height: AppTheme.paddingL),

            // --- 3. ÜRÜN DURUM DAĞILIMI (PIE CHART) ---
            AnalysisChartCard(
              title: "analysis.distribution_title".tr(),
              chart: PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 40,
                  sections: [
                    PieChartSectionData(
                      value: opportunities.length.toDouble(),
                      title: opportunities.isNotEmpty ? "${opportunities.length}" : "",
                      color: AppTheme.secondaryGreen,
                      radius: 50,
                      titleStyle: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    PieChartSectionData(
                      value: trackingOnly.length.toDouble(),
                      title: trackingOnly.isNotEmpty ? "${trackingOnly.length}" : "",
                      color: AppTheme.primaryBlue.withValues(alpha: 0.6),
                      radius: 40,
                      titleStyle: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    if (allProducts.isEmpty)
                      PieChartSectionData(
                        value: 1,
                        title: "!",
                        color: Colors.grey.withValues(alpha: 0.2),
                        radius: 30,
                      ),
                  ],
                ),
              ),
              legend: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendItem(color: AppTheme.secondaryGreen, label: "analysis.status_deal".tr()),
                  const SizedBox(width: 20),
                  _LegendItem(color: AppTheme.primaryBlue.withValues(alpha: 0.6), label: "analysis.status_tracking".tr()),
                ],
              ),
            ),
            SizedBox(height: AppTheme.paddingL),

            // --- 4. PLATFORM ANALİZİ ---
            AnalysisChartCard(
              title: "analysis.platform_title".tr(),
              chart: ListView(
                physics: const NeverScrollableScrollPhysics(),
                children: allProducts.isEmpty
                    ? [Center(child: Text("analysis.no_data".tr()))]
                    : sortedPlatforms.map((e) {
                        return PlatformStatItem(
                          platform: e.key,
                          count: e.value,
                          percentage: e.value / allProducts.length,
                          color: _getPlatformColor(e.key),
                        );
                      }).toList(),
              ),
            ),
            SizedBox(height: AppTheme.paddingL),

            // --- 5. EN İYİ FIRSATLAR LİSTESİ ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "analysis.best_deals".tr(),
                  style: GoogleFonts.poppins(
                    fontSize: AppResponsive.scaleFont(context, 18),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (opportunities.isNotEmpty)
                  Text(
                    "analysis.count_deals".tr(args: [opportunities.length.toString()]),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppTheme.secondaryGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            if (opportunities.isEmpty)
              _EmptyDealPlaceholder()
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

  Color _getPlatformColor(String platform) {
    if (platform.contains("Trendyol")) return Colors.orange;
    if (platform.contains("Amazon")) return Colors.amber;
    if (platform.contains("Hepsiburada")) return Colors.deepOrange;
    if (platform.contains("N11")) return Colors.purple;
    return AppTheme.primaryBlue;
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _EmptyDealPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Icon(Icons.local_offer_outlined, size: 64, color: Colors.grey.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text("analysis.empty_deals".tr(), style: GoogleFonts.poppins(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
