import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/app_theme.dart';
import '../../core/app_responsive.dart';

class NotificationEmptyPlaceholder extends StatelessWidget {
  final bool isDark;
  final IconData? icon;
  final String? title;
  final String? message;

  const NotificationEmptyPlaceholder({
    super.key,
    required this.isDark,
    this.icon,
    this.title,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppTheme.textSubDark : AppTheme.textSubLight;
    final iconColor = isDark ? Colors.grey[800] : Colors.grey[300];

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon ?? Icons.notifications_none_outlined,
            size: AppResponsive.scaleFont(context, 72),
            color: iconColor,
          ),
          SizedBox(height: AppTheme.paddingL),
          Text(
            title ?? 'notifications.permission_required_title'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? AppTheme.textMainDark : AppTheme.textMainLight,
              fontSize: AppResponsive.scaleFont(context, 18),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppTheme.paddingS),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppResponsive.isTablet(context) ? 120 : 48,
            ),
            child: Text(
              message ?? 'notifications.permission_required_desc'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: AppResponsive.scaleFont(context, 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
