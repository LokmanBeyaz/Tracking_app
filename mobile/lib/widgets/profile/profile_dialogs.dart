import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../utils/app_dialogs.dart';

class ProfileDialogs {
  static Future<bool?> showPermissionDialog(BuildContext context) {
    return AppDialogs.showConfirmDialog(
      context: context,
      title: 'profile.permission_title'.tr(),
      content: 'profile.permission_desc'.tr(),
      confirmText: 'profile.permission_accept'.tr(),
      cancelText: 'profile.permission_deny'.tr(),
      icon: Icons.notifications_active_rounded,
      confirmColor: const Color(0xFF2D7BFE),
    );
  }

  static Future<void> showSettingsDialog(BuildContext context) {
    return AppDialogs.showInfoDialog(
      context: context,
      title: 'profile.permission_title'.tr(),
      content: 'profile.permission_settings_desc'.tr(),
      icon: Icons.settings_suggest_rounded,
      color: const Color(0xFF2D7BFE),
      onConfirm: () => openAppSettings(),
    );
  }
}
