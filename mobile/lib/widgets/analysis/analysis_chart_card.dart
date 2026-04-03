import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_theme.dart';
import '../../core/app_responsive.dart';

class AnalysisChartCard extends StatelessWidget {
  final String title;
  final Widget chart;
  final Widget? legend;

  const AnalysisChartCard({
    super.key,
    required this.title,
    required this.chart,
    this.legend,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(AppTheme.paddingL),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: isDark ? [] : AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: GoogleFonts.poppins(
              fontSize: AppResponsive.scaleFont(context, 12),
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: AppTheme.paddingL),
          SizedBox(
            height: 200,
            child: chart,
          ),
          if (legend != null) ...[
            SizedBox(height: AppTheme.paddingL),
            legend!,
          ],
        ],
      ),
    );
  }
}
