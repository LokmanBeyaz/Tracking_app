import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:tracking_app/providers/notification_provider.dart';
import '../widgets/notifications/notification_item.dart';
import '../widgets/notifications/notification_permission_card.dart';
import '../widgets/notifications/notification_empty_placeholder.dart';
import '../utils/toast_helper.dart';

import '../core/app_theme.dart';
import '../core/app_responsive.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    // Ekran açıldığında verileri ve izin durumunu tazele
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationProvider.notifier).fetchNotifications();
      ref.read(notificationProvider.notifier).checkPermissionStatus();
    });
  }

  void _markAllAsRead() {
    ref.read(notificationProvider.notifier).markAllAsRead();
  }

  void _navigateToProduct(BuildContext context, Map<String, dynamic> notif) {
    if (notif['ProductID'] != null) {
      final product = ProductModel.fromJson(notif);
      context.push('/product-detail', extra: product);
    } else {
      ToastHelper.warning(context, "Bu bildirime ait ürün detayı bulunamadı.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? AppTheme.bgDark : AppTheme.bgLight;
    final textColor = isDark ? AppTheme.textMainDark : AppTheme.textMainLight;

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
          icon: const Icon(Icons.arrow_back, color: AppTheme.primaryBlue),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'notifications.title'.tr(),
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: AppResponsive.scaleFont(context, 18),
          ),
        ),
        centerTitle: true,
        actions: [
          if (!isEmpty)
            IconButton(
              icon: const Icon(Icons.done_all, color: AppTheme.primaryBlue),
              onPressed: _markAllAsRead,
              tooltip: "Hepsini okundu işaretle",
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: state.isLoading && state.notifications.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : (state.isPermissionGranted && isEmpty)
              ? Column(
                  children: [
                    const Spacer(flex: 2),
                    NotificationEmptyPlaceholder(
                      isDark: isDark,
                      icon: Icons.notifications_off_outlined,
                      title: 'notifications.empty_title'.tr(),
                      message: 'notifications.empty_desc'.tr(),
                    ),
                    const Spacer(flex: 3),
                  ],
                )
              : ListView(
                  padding: EdgeInsets.all(AppTheme.paddingM),
                  children: [
                    if (!state.isPermissionGranted) ...[
                      NotificationPermissionCard(
                        isDark: isDark,
                        onRequestPermission: () {
                          ref
                              .read(notificationProvider.notifier)
                              .requestNotificationPermission();
                        },
                      ),
                      SizedBox(height: AppTheme.paddingXL),
                      NotificationEmptyPlaceholder(
                        isDark: isDark,
                        icon: Icons.lock_outline,
                      ),
                    ] else ...[
                      if (todayNotifications.isNotEmpty) ...[
                        _buildSectionTitle(
                          'notifications.today'.tr(),
                          AppTheme.primaryBlue,
                        ),
                        SizedBox(height: AppTheme.paddingS),
                        ...todayNotifications.map(
                          (notif) => NotificationItem(
                            notif: notif,
                            isDark: isDark,
                            onTap: () => _navigateToProduct(context, notif),
                          ),
                        ),
                        SizedBox(height: AppTheme.paddingM),
                      ],
                      if (yesterdayNotifications.isNotEmpty) ...[
                        _buildSectionTitle(
                          'notifications.yesterday'.tr(),
                          AppTheme.primaryBlue,
                        ),
                        SizedBox(height: AppTheme.paddingS),
                        ...yesterdayNotifications.map(
                          (notif) => NotificationItem(
                            notif: notif,
                            isDark: isDark,
                            onTap: () => _navigateToProduct(context, notif),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        color: color,
        fontWeight: FontWeight.bold,
        fontSize: AppResponsive.scaleFont(context, 12),
        letterSpacing: 1.2,
      ),
    );
  }
}
