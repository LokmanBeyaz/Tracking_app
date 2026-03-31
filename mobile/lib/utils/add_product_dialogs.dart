import 'package:flutter/material.dart';
import './app_dialogs.dart';

class AddProductDialogs {
  static void showErrorDialog({
    required BuildContext context,
    required String title,
    required String message,
    required IconData icon,
    required Color color,
  }) {
    AppDialogs.showInfoDialog(
      context: context,
      title: title,
      content: message,
      icon: icon,
      color: color,
    );
  }
}
