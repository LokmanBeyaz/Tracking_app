import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/product_provider.dart';
import '../utils/add_product_dialogs.dart';
import 'add_product_text_field.dart';
import 'add_product_components.dart';
import '../utils/price_utils.dart';

import '../core/app_theme.dart';
import '../core/app_responsive.dart';
import '../utils/toast_helper.dart';

class AddProductSheet extends ConsumerStatefulWidget {
  const AddProductSheet({super.key});

  @override
  ConsumerState<AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends ConsumerState<AddProductSheet> {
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
        title: "Eksik Bilgi",
        message: "Lütfen tüm alanları doldurun.",
        icon: Icons.warning_amber_rounded,
        color: AppTheme.warningOrange,
      );
      return;
    }

    if (!url.startsWith('http')) {
      AddProductDialogs.showErrorDialog(
        context: context,
        title: "Geçersiz Link",
        message: "Lütfen geçerli bir ürün linki yapıştırın.",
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
        context.pop();
        ToastHelper.success(context, 'Ürün başarıyla takibe alındı! 🎉');
      } else {
        AddProductDialogs.showErrorDialog(
          context: context,
          title: "common.error".tr(),
          message: errorMessage.tr(),
          icon: errorMessage.contains("zaten")
              ? Icons.info_outline
              : Icons.error_outline,
          color: errorMessage.contains("zaten") ? AppTheme.primaryBlue : AppTheme.errorRed,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return PopScope(
      canPop: !_isLoading,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Container(
            padding: EdgeInsets.only(
              left: AppTheme.paddingM,
              right: AppTheme.paddingM,
              top: AppTheme.paddingM,
              bottom: bottomPadding + AppTheme.paddingM,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusL)),
            ),
            child: AbsorbPointer(
              absorbing: _isLoading,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                      ),
                    ),
                  ),
                  SizedBox(height: AppTheme.paddingS),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Yeni Ürün Takibi",
                        style: GoogleFonts.poppins(
                          fontSize: AppResponsive.scaleFont(context, 20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _isLoading ? null : () => context.pop(),
                      ),
                    ],
                  ),
                  SizedBox(height: AppTheme.paddingM),
                  const AddProductLabel(label: "Ürün Linki"),
                  AddProductTextField(
                    controller: _urlController,
                    hint: "https://...",
                    icon: Icons.link,
                    color: AppTheme.primaryBlue,
                    isLoading: _isLoading,
                  ),
                  SizedBox(height: AppTheme.paddingM),
                  const AddProductLabel(label: "Hedef Fiyat"),
                  AddProductTextField(
                    controller: _priceController,
                    hint: "Örn: 15.000",
                    icon: Icons.notifications_active_outlined,
                    color: AppTheme.warningOrange,
                    isPrice: true,
                    isLoading: _isLoading,
                  ),
                  SizedBox(height: AppTheme.paddingL),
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
