import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracking_app/providers/notification_provider.dart';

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
      return Icons.trending_down;
    } else if (type == 'System' || type == 'system') {
      return Icons.info_outline;
    }
    return Icons.notifications;
  }

  Color _getColorForType(String? type) {
    if (type == 'PriceDrop' || type == 'price_drop') {
      return Colors.green;
    } else if (type == 'System' || type == 'system') {
      return Colors.blue;
    }
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textColor = isDark ? Colors.white : const Color(0xFF222222);
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final unreadBgColor = isDark
        ? const Color(0xFF1A1A1A)
        : const Color(0xFFF9FAFF);

    bool isRead = false;
    if (notif["IsRead"] != null) {
      if (notif["IsRead"] is bool) {
        isRead = notif["IsRead"];
      } else if (notif["IsRead"] is int) {
        isRead = notif["IsRead"] == 1;
      }
    }

    final bgColor = isRead ? Colors.transparent : unreadBgColor;
    String titleText = notif["Title"] ?? 'Bildirim';
    String messageText = notif["Message"] ?? '';

    if (notif['Type'] == 'PriceDrop' || notif['Type'] == 'price_drop') {
      titleText = 'Fiyat Düştü! 🎉';
      final String pName = notif['ProductName'] ?? 'Ürün';
      final String tPrice = notif['TargetPrice']?.toString() ?? 'hedef';
      final String cPrice = notif['CurrentPrice']?.toString() ?? 'fiyat';
      messageText =
          '$pName ürününüzün fiyatı düştü $cPrice TL (Hedef fiyat: $tPrice TL)';
    } else if (titleText.startsWith("notifications.")) {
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
      key: Key(notifId.toString()),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        ref.read(notificationProvider.notifier).deleteNotification(notifId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Bildirim silindi."),
            duration: Duration(seconds: 1),
          ),
        );
      },
      background: Container(
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? Colors.white10 : Colors.black12,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.image_not_supported,
                            color: subtitleColor,
                            size: 24,
                          ),
                        )
                      : Icon(
                          _getIconForType(notif['Type']),
                          color: _getColorForType(notif['Type']),
                          size: 24,
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            titleText,
                            style: TextStyle(
                              fontWeight: isRead
                                  ? FontWeight.normal
                                  : FontWeight.bold,
                              fontSize: 14,
                              color: textColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timeStr,
                          style: TextStyle(fontSize: 11, color: subtitleColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      messageText,
                      style: TextStyle(
                        fontSize: 13,
                        color: subtitleColor,
                        height: 1.4,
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
