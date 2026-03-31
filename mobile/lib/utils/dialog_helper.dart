import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import './app_dialogs.dart';

class DialogHelper {
  DialogHelper._();

  /// Kullanıcı çıkış onayı diyaloğu
  static void showLogoutDialog({
    required BuildContext context,
    required VoidCallback onConfirm,
  }) {
    AppDialogs.showConfirmDialog(
      context: context,
      title: 'home.logout_confirm_title'.tr(),
      content: 'home.logout_confirm_msg'.tr(),
      confirmText: 'home.logout_confirm'.tr(),
      cancelText: 'home.logout_cancel'.tr(),
      confirmColor: Colors.redAccent,
      icon: Icons.logout_rounded,
      onConfirm: onConfirm,
    );
  }
}
