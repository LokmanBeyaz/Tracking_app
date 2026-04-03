import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dialogs/dialog_transitions.dart';
import 'dialogs/confirm_dialog_view.dart';
import 'dialogs/input_dialog_view.dart';
import 'dialogs/info_dialog_view.dart';
import '../widgets/home/add_product_dialog_view.dart';

class AppDialogs {
  AppDialogs._();

  /// Onay Diyaloğu (Silme, Çıkış vs.)
  static Future<bool?> showConfirmDialog({
    required BuildContext context,
    required String title,
    required String content,
    required String confirmText,
    VoidCallback? onConfirm,
    String? cancelText,
    Color confirmColor = const Color(0xFF4E6AFF),
    IconData? icon,
  }) {
    return DialogTransitions.showCustomDialog<bool>(
      context: context,
      child: ConfirmDialogView(
        title: title,
        content: content,
        confirmText: confirmText,
        onConfirm: onConfirm,
        cancelText: cancelText ?? "common.cancel".tr(),
        confirmColor: confirmColor,
        icon: icon,
      ),
    );
  }

  /// Giriş Diyaloğu (Fiyat güncelleme vs.)
  static Future<void> showInputDialog({
    required BuildContext context,
    required String title,
    required String labelText,
    required String initialValue,
    required Function(String) onConfirm,
    TextInputType keyboardType = TextInputType.text,
    IconData? icon = Icons.edit_rounded,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return DialogTransitions.showCustomDialog(
      context: context,
      child: InputDialogView(
        title: title,
        labelText: labelText,
        initialValue: initialValue,
        onConfirm: onConfirm,
        keyboardType: keyboardType,
        icon: icon,
        inputFormatters: inputFormatters,
      ),
    );
  }

  /// Bilgi Diyaloğu (Success/Error)
  static Future<void> showInfoDialog({
    required BuildContext context,
    required String title,
    required String content,
    required IconData icon,
    required Color color,
    VoidCallback? onConfirm,
  }) {
    return DialogTransitions.showCustomDialog(
      context: context,
      child: InfoDialogView(
        title: title,
        content: content,
        icon: icon,
        color: color,
        onConfirm: onConfirm,
      ),
    );
  }

  /// Yeni Ürün Ekleme Diyaloğu
  static Future<void> showAddProductDialog(BuildContext context) {
    return DialogTransitions.showCustomDialog(
      context: context,
      child: const AddProductDialogView(),
    );
  }
}
