import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_theme.dart';
import '../../core/app_responsive.dart';

class ConfirmDialogView extends StatelessWidget {
  final String title;
  final String content;
  final String confirmText;
  final VoidCallback? onConfirm;
  final String cancelText;
  final Color confirmColor;
  final IconData? icon;

  const ConfirmDialogView({
    super.key,
    required this.title,
    required this.content,
    required this.confirmText,
    this.onConfirm,
    required this.cancelText,
    this.confirmColor = AppTheme.primaryBlue,
    this.icon,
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
                if (icon != null) ...[
                  Container(
                    padding: EdgeInsets.all(AppTheme.paddingM),
                    decoration: BoxDecoration(
                      color: confirmColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: confirmColor, size: 32),
                  ),
                  SizedBox(height: AppTheme.paddingM),
                ],
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: AppResponsive.scaleFont(context, 20),
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppTheme.textMainDark
                        : AppTheme.textMainLight,
                  ),
                ),
                SizedBox(height: AppTheme.paddingS),
                Text(
                  content,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: AppResponsive.scaleFont(context, 14),
                    color: isDark
                        ? AppTheme.textSubDark
                        : AppTheme.textSubLight,
                  ),
                ),
                SizedBox(height: AppTheme.paddingXL),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusM,
                            ),
                          ),
                        ),
                        child: Text(
                          cancelText,
                          style: GoogleFonts.poppins(
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: AppTheme.paddingS),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context, true);
                          if (onConfirm != null) {
                            onConfirm!();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: confirmColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusM,
                            ),
                          ),
                        ),
                        child: Text(
                          confirmText,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
