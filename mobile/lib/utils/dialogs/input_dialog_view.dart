import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/app_theme.dart';
import '../../core/app_responsive.dart';

class InputDialogView extends StatefulWidget {
  final String title;
  final String labelText;
  final String initialValue;
  final Function(String) onConfirm;
  final TextInputType keyboardType;
  final IconData? icon;
  final List<TextInputFormatter>? inputFormatters;

  const InputDialogView({
    super.key,
    required this.title,
    required this.labelText,
    required this.initialValue,
    required this.onConfirm,
    this.keyboardType = TextInputType.text,
    this.icon = Icons.edit_rounded,
    this.inputFormatters,
  });

  @override
  State<InputDialogView> createState() => _InputDialogViewState();
}

class _InputDialogViewState extends State<InputDialogView> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            constraints: const BoxConstraints(maxWidth: 400),
            padding: EdgeInsets.all(AppTheme.paddingL),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.bgDark : Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusL),
              boxShadow: isDark ? [] : AppTheme.cardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: AppTheme.primaryBlue),
                      SizedBox(width: AppTheme.paddingS),
                    ],
                    Expanded(
                      child: Text(
                        widget.title,
                        style: GoogleFonts.poppins(
                          fontSize: AppResponsive.scaleFont(context, 18),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppTheme.paddingL),
                TextField(
                  controller: _controller,
                  keyboardType: widget.keyboardType,
                  autofocus: true,
                  style: GoogleFonts.poppins(),
                  decoration: InputDecoration(
                    labelText: widget.labelText,
                    labelStyle: GoogleFonts.poppins(color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
                    ),
                  ),
                  inputFormatters: widget.inputFormatters,
                ),
                SizedBox(height: AppTheme.paddingL),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onConfirm(_controller.text);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      ),
                    ),
                    child: Text(
                      "common.update".tr(),
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
