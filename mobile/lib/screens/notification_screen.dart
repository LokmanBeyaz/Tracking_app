import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:tracking_app/providers/notification_provider.dart';
import '../widgets/notifications/notification_item.dart';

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
                  ...todayNotifications.map(
                    (notif) => NotificationItem(
                      notif: notif,
                      isDark: isDark,
                      onTap: () => _navigateToProduct(context, notif),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                if (yesterdayNotifications.isNotEmpty) ...[
                  _buildSectionTitle('notifications.yesterday'.tr(), blueColor),
                  const SizedBox(height: 12),
                  ...yesterdayNotifications.map(
                    (notif) => NotificationItem(
                      notif: notif,
                      isDark: isDark,
                      onTap: () => _navigateToProduct(context, notif),
                    ),
                  ),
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
}
