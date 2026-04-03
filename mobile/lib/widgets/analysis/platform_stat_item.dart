import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/app_theme.dart';
import '../../core/app_responsive.dart';

class PlatformStatItem extends StatelessWidget {
  final String platform;
  final int count;
  final double percentage; // 0.0 - 1.0 arası
  final Color color;

  const PlatformStatItem({
    super.key,
    required this.platform,
    required this.count,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppTheme.paddingM),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                platform,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: AppResponsive.scaleFont(context, 13),
                ),
              ),
              Text(
                "analysis.product_count".tr(namedArgs: {'count': count.toString()}),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: AppResponsive.scaleFont(context, 12),
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                height: 8,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: percentage,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
