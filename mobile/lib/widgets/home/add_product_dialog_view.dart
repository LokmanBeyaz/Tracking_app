import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/product_provider.dart';
import '../../utils/add_product_dialogs.dart';
import '../add_product_text_field.dart';
import '../add_product_components.dart';
import '../../utils/price_utils.dart';
import '../../core/app_theme.dart';
import '../../core/app_responsive.dart';
import '../../utils/toast_helper.dart';

class AddProductDialogView extends ConsumerStatefulWidget {
  const AddProductDialogView({super.key});

  @override
  ConsumerState<AddProductDialogView> createState() =>
      _AddProductDialogViewState();
}

class _AddProductDialogViewState extends ConsumerState<AddProductDialogView> {
  final _urlController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _urlController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() async {
    FocusScope.of(context).unfocus();

    final url = _urlController.text.trim();
    final targetPrice = PriceUtils.parseTurkishPrice(_priceController.text);

    if (url.isEmpty || targetPrice == null) {
      AddProductDialogs.showErrorDialog(
        context: context,
        title: "product.missing_info_title".tr(),
        message: "product.fill_all_fields".tr(),
        icon: Icons.warning_amber_rounded,
        color: AppTheme.warningOrange,
      );
      return;
    }

    if (!url.startsWith('http')) {
      AddProductDialogs.showErrorDialog(
        context: context,
        title: "product.invalid_url".tr(),
        message: "product.invalid_url".tr(),
        icon: Icons.link_off,
        color: AppTheme.errorRed,
      );
      return;
    }

    setState(() => _isLoading = true);

    final errorMessage = await ref
        .read(productProvider.notifier)
        .addProduct(url, targetPrice);

    if (mounted) {
      setState(() => _isLoading = false);

      if (errorMessage == null) {
        Navigator.pop(context);
        ToastHelper.success(context, "product.success_add".tr());
      } else {
        // Backend'den gelen anahtarı çevir (veya ham mesajı göster)
        final translatedMessage = errorMessage.tr();
        final isAlreadyTracking = errorMessage == "product.already_tracking" || 
                                 errorMessage.contains("zaten"); // Geriye dönük uyumluluk için

        AddProductDialogs.showErrorDialog(
          context: context,
          title: "product.error_title".tr(),
          message: translatedMessage,
          icon: isAlreadyTracking ? Icons.info_outline : Icons.error_outline,
          color: isAlreadyTracking ? AppTheme.primaryBlue : AppTheme.errorRed,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            constraints: const BoxConstraints(maxWidth: 450),
            padding: EdgeInsets.all(AppTheme.paddingL),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.bgDark : Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusL),
              boxShadow: isDark ? [] : AppTheme.cardShadow,
            ),
            child: AbsorbPointer(
              absorbing: _isLoading,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "product.add_title".tr(),
                        style: GoogleFonts.poppins(
                          fontSize: AppResponsive.scaleFont(context, 20),
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppTheme.textMainDark
                              : AppTheme.textMainLight,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _isLoading
                            ? null
                            : () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  SizedBox(height: AppTheme.paddingM),
                  AddProductLabel(label: "product.url_label".tr()),
                  AddProductTextField(
                    controller: _urlController,
                    hint: "product.url_hint".tr(),
                    icon: Icons.link,
                    color: AppTheme.primaryBlue,
                    isLoading: _isLoading,
                  ),
                  SizedBox(height: AppTheme.paddingM),
                  AddProductLabel(label: "product.target_label".tr()),
                  AddProductTextField(
                    controller: _priceController,
                    hint: "product.target_hint".tr(),
                    icon: Icons.payments_outlined,
                    color: AppTheme.secondaryGreen,
                    isPrice: true,
                    isLoading: _isLoading,
                  ),
                  SizedBox(height: AppTheme.paddingXL),
                  AddProductSubmitButton(
                    isLoading: _isLoading,
                    onPressed: _isLoading ? null : _submit,
                  ),
                  AddProductLoadingMessage(isLoading: _isLoading),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
