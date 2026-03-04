import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:tracking_app/providers/notification_provider.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    // Ekran açıldığında verileri tazele
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationProvider.notifier).fetchNotifications();
    });
  }

  void _markAllAsRead() {
    ref.read(notificationProvider.notifier).markAllAsRead();
  }

  void _navigateToProduct(BuildContext context, Map<String, dynamic> notif) {
    if (notif['ProductID'] != null) {
      // Backend'den Product bilgileri join ile geliyordu (ProductName, ProductURL, CurrentPrice vs)
      // JSON'u ProductModel'e çevirelim
      final product = ProductModel.fromJson(notif);
      context.push('/product-detail', extra: product);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Bu bildirime ait ürün detayı bulunamadı."),
        ),
      );
    }
  }

  IconData _getIconForType(String? type) {
    switch (type) {
      case 'PriceDrop':
        return Icons.sell;
      case 'TargetReached':
        return Icons.my_location;
      case 'System':
        return Icons.info_outline;
      default:
        return Icons.notifications;
    }
  }

  Color _getColorForType(String? type) {
    switch (type) {
      case 'PriceDrop':
        return Colors.green;
      case 'TargetReached':
        return Colors.orange;
      case 'System':
        return const Color(0xFF2D7BFE);
      default:
        return const Color(0xFF2D7BFE);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF222222);
    final blueColor = const Color(0xFF2D7BFE);

    // Bildirimleri Bugün ve Dün diye ayıralım
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    List<Map<String, dynamic>> todayNotifications = [];
    List<Map<String, dynamic>> yesterdayNotifications = [];

    for (var n in state.notifications) {
      DateTime date;
      try {
        final DateTime createdAt = n['CreatedAt'] != null
            ? DateTime.parse(n['CreatedAt'].toString()).toLocal()
            : DateTime.now();
        date = DateTime(createdAt.year, createdAt.month, createdAt.day);
      } catch (e) {
        // Hata durumunda bugüne atalım ki liste tamamlansın, uygulama çökmesin
        date = today;
      }

      if (date == today) {
        todayNotifications.add(n);
      } else {
        yesterdayNotifications.add(n);
      }
    }

    final bool isEmpty =
        todayNotifications.isEmpty && yesterdayNotifications.isEmpty;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: blueColor),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'notifications.title'.tr(),
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.done_all, color: blueColor),
            onPressed: _markAllAsRead,
            tooltip: "Hepsini okundu işaretle",
          ),
        ],
      ),
      body: state.isLoading && state.notifications.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.error != null && state.notifications.isEmpty
          ? Center(child: Text(state.error!))
          : isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: isDark ? Colors.grey[700] : Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'notifications.empty'.tr(),
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                if (todayNotifications.isNotEmpty) ...[
                  _buildSectionTitle('notifications.today'.tr(), blueColor),
                  const SizedBox(height: 12),
                  ...todayNotifications
                      .map((notif) => _buildNotificationItem(notif, isDark))
                      .toList(),
                  const SizedBox(height: 24),
                ],
                if (yesterdayNotifications.isNotEmpty) ...[
                  _buildSectionTitle('notifications.yesterday'.tr(), blueColor),
                  const SizedBox(height: 12),
                  ...yesterdayNotifications
                      .map((notif) => _buildNotificationItem(notif, isDark))
                      .toList(),
                ],
              ],
            ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        color: color,
        fontWeight: FontWeight.bold,
        fontSize: 12,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> notif, bool isDark) {
    final textColor = isDark ? Colors.white : const Color(0xFF222222);
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final unreadBgColor = isDark
        ? const Color(0xFF1A1A1A)
        : const Color(0xFFF9FAFF);

    // MSSQL'den BIT geldiğinde bazen bool, bazen int (1/0) olabilir. Map üzerinden güvenli alım.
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

    // Check if we need to use dynamic translations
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

    // Zaman formatı güvenliği
    String timeStr = "";
    if (notif['CreatedAt'] != null) {
      try {
        final dt = DateTime.parse(notif['CreatedAt'].toString()).toLocal();
        timeStr =
            "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
      } catch (e) {
        timeStr = "--:--"; // Parse hatası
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
        onTap: () => _navigateToProduct(context, notif),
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
              // Sol Tarafta Resim Gösterimi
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
