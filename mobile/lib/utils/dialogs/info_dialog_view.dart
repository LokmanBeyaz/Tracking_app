import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_theme.dart';
import '../../core/app_responsive.dart';

class InfoDialogView extends StatelessWidget {
  final String title;
  final String content;
  final IconData icon;
  final Color color;
  final VoidCallback? onConfirm;

  const InfoDialogView({
    super.key,
    required this.title,
    required this.content,
    required this.icon,
    required this.color,
    this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            constraints: const BoxConstraints(maxWidth: 400),
            padding: EdgeInsets.all(AppTheme.paddingL),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.bgDark : Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusL),
              boxShadow: isDark ? [] : AppTheme.cardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(AppTheme.paddingM),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 40),
                ),
                SizedBox(height: AppTheme.paddingL),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: AppResponsive.scaleFont(context, 20),
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.textMainDark : AppTheme.textMainLight,
                  ),
                ),
                SizedBox(height: AppTheme.paddingS),
                Text(
                  content,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: AppResponsive.scaleFont(context, 14),
                    color: isDark ? AppTheme.textSubDark : AppTheme.textSubLight,
                  ),
                ),
                SizedBox(height: AppTheme.paddingXL),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      if (onConfirm != null) onConfirm!();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      ),
                    ),
                    child: Text(
                      "Tamam",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
