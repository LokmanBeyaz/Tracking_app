import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracking_app/providers/notification_provider.dart';
import '../../utils/toast_helper.dart';
import '../../core/app_theme.dart';
import '../../core/app_responsive.dart';

class NotificationItem extends ConsumerWidget {
  final Map<String, dynamic> notif;
  final bool isDark;
  final VoidCallback onTap;

  const NotificationItem({
    super.key,
    required this.notif,
    required this.isDark,
    required this.onTap,
  });

  IconData _getIconForType(String? type) {
    if (type == 'PriceDrop' || type == 'price_drop') {
      return Icons.trending_down_rounded;
    } else if (type == 'System' || type == 'system') {
      return Icons.info_outline_rounded;
    }
    return Icons.notifications_none_rounded;
  }

  Color _getColorForType(String? type) {
    if (type == 'PriceDrop' || type == 'price_drop') {
      return AppTheme.secondaryGreen;
    } else if (type == 'System' || type == 'system') {
      return AppTheme.primaryBlue;
    }
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textColor = isDark ? AppTheme.textMainDark : AppTheme.textMainLight;
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];

    bool isRead = false;
    if (notif["IsRead"] != null) {
      if (notif["IsRead"] is bool) {
        isRead = notif["IsRead"];
      } else if (notif["IsRead"] is int) {
        isRead = notif["IsRead"] == 1;
      }
    }

    // Okunmamış vurgusu (Hafif bir arka plan veya yan çizgi yerine daha premium bir nokta)
    final unreadBg = !isRead
        ? AppTheme.primaryBlue.withValues(alpha: 0.05)
        : Colors.transparent;

    String titleText = notif["Title"] ?? 'Bildirim';
    String messageText = notif["Message"] ?? '';

    if (titleText.startsWith("notifications.")) {
      titleText = titleText.tr();
    }

    final int notifId = notif["NotificationID"] ?? 0;
    final ProductModel pm = ProductModel.fromJson(notif);
    final String imageUrl = pm.imageUrl;

    String timeStr = "";
    if (notif['CreatedAt'] != null) {
      try {
        final dt = DateTime.parse(notif['CreatedAt'].toString()).toLocal();
        timeStr =
            "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
      } catch (e) {
        timeStr = "--:--";
      }
    }

    return Dismissible(
      key: Key("notif_$notifId"),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        ref.read(notificationProvider.notifier).deleteNotification(notifId);
        ToastHelper.info(context, "notifications.deleted".tr());
      },
      background: Container(
        margin: EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppTheme.errorRed,
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
        ),
        child: const Icon(
          Icons.delete_sweep_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(AppTheme.paddingM),
          decoration: BoxDecoration(
            color: isDark
                ? (isRead ? Colors.transparent : Colors.white.withValues(alpha: 0.03))
                : (isRead ? Colors.white : unreadBg),
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
            border: Border.all(
              color: !isRead
                  ? AppTheme.primaryBlue.withValues(alpha: 0.2)
                  : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.03)),
              width: 1,
            ),
            boxShadow: (!isDark && isRead) ? AppTheme.cardShadow : [],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. GÖRSEL/İKON ALANI
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey[50],
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            _getIconForType(notif['Type']),
                            color: _getColorForType(notif['Type']),
                          ),
                        )
                      : Icon(
                          _getIconForType(notif['Type']),
                          color: _getColorForType(notif['Type']),
                        ),
                ),
              ),
              const SizedBox(width: 16),

              // 2. METİN ALANI
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            titleText,
                            style: GoogleFonts.poppins(
                              fontWeight: isRead
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                              fontSize: AppResponsive.scaleFont(context, 14),
                              color: textColor,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      messageText,
                      style: GoogleFonts.poppins(
                        fontSize: AppResponsive.scaleFont(context, 12),
                        color: subtitleColor,
                        height: 1.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      timeStr,
                      style: GoogleFonts.poppins(
                        fontSize: AppResponsive.scaleFont(context, 10),
                        color: subtitleColor?.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
