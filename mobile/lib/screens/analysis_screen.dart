import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/product_model.dart';
import '../providers/analysis_provider.dart';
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
    final state = ref.watch(analysisProvider);
    final controller = ref.read(analysisProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text("analysis.title".tr(), style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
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
            SavingsStatCard(
              totalSavingsFormatted: PriceUtils.formatPrice(state.totalSavings),
              opportunitiesCount: state.opportunities.length,
            ),
            SizedBox(height: AppTheme.paddingL),
            _buildQuickStats(state),
            SizedBox(height: AppTheme.paddingL),
            _buildDistributionChart(state),
            SizedBox(height: AppTheme.paddingL),
            _buildPlatformAnalysis(state, controller),
            SizedBox(height: AppTheme.paddingL),
            _buildOpportunitiesHeader(context, state.opportunities.length),
            const SizedBox(height: 16),
            if (state.opportunities.isEmpty)
              _EmptyDealPlaceholder()
            else
              _buildOpportunitiesList(state.opportunities),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(AnalysisState state) {
    return Row(
      children: [
        Expanded(
          child: StatBox(
            icon: Icons.track_changes_outlined,
            iconColor: AppTheme.primaryBlue,
            title: "analysis.total_tracking".tr(),
            value: "${state.allProducts.length}",
          ),
        ),
        SizedBox(width: AppTheme.paddingM),
        Expanded(
          child: StatBox(
            icon: Icons.trending_down_rounded,
            iconColor: AppTheme.secondaryGreen,
            title: "analysis.max_drop".tr(),
            value: "%${state.maxDropPercent.toStringAsFixed(0)}",
          ),
        ),
      ],
    );
  }

  Widget _buildDistributionChart(AnalysisState state) {
    return AnalysisChartCard(
      title: "analysis.distribution_title".tr(),
      chart: PieChart(
        PieChartData(
          sectionsSpace: 4,
          centerSpaceRadius: 40,
          sections: [
            PieChartSectionData(
              value: state.opportunities.length.toDouble(),
              title: state.opportunities.isNotEmpty ? "${state.opportunities.length}" : "",
              color: AppTheme.secondaryGreen,
              radius: 50,
              titleStyle: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            PieChartSectionData(
              value: state.trackingOnly.length.toDouble(),
              title: state.trackingOnly.isNotEmpty ? "${state.trackingOnly.length}" : "",
              color: AppTheme.primaryBlue.withValues(alpha: 0.6),
              radius: 40,
              titleStyle: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            if (state.allProducts.isEmpty)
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
    );
  }

  Widget _buildPlatformAnalysis(AnalysisState state, AnalysisController controller) {
    return AnalysisChartCard(
      title: "analysis.platform_title".tr(),
      chart: ListView(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        children: state.allProducts.isEmpty
            ? [Center(child: Text("analysis.no_data".tr()))]
            : state.sortedPlatforms.map((e) {
                return PlatformStatItem(
                  platform: e.key,
                  count: e.value,
                  percentage: e.value / state.allProducts.length,
                  color: controller.getPlatformColor(e.key),
                );
              }).toList(),
      ),
    );
  }

  Widget _buildOpportunitiesHeader(BuildContext context, int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "analysis.best_deals".tr(),
          style: GoogleFonts.poppins(
            fontSize: AppResponsive.scaleFont(context, 18),
            fontWeight: FontWeight.bold,
          ),
        ),
        if (count > 0)
          Text(
            "analysis.count_deals".tr(args: [count.toString()]),
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppTheme.secondaryGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _buildOpportunitiesList(List<ProductModel> opportunities) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: opportunities.length,
      itemBuilder: (context, index) => ProductCard(product: opportunities[index]),
    );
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
