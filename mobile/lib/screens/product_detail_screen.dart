import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_theme.dart';
import '../core/app_responsive.dart';
import '../models/product_model.dart';
import '../providers/product_provider.dart';
import '../providers/product_detail_provider.dart';
import '../utils/toast_helper.dart';
import '../utils/app_dialogs.dart';
import '../utils/price_utils.dart';
import '../utils/price_input_formatter.dart';

import '../widgets/product_detail/image_gallery.dart';
import '../widgets/product_detail/product_info_header.dart';
import '../widgets/product_detail/price_comparison_section.dart';
import '../widgets/product_detail/product_detail_actions.dart';
import '../widgets/product_detail/price_history_list.dart';

class ProductDetailScreen extends ConsumerWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(productDetailProvider(product));
    final controller = ref.read(productDetailProvider(product).notifier);

    final currentProduct = state.product;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final lowestPrice = state.history.isEmpty
        ? currentProduct.currentPrice
        : state.history
            .map((h) => (h['Price'] as num).toDouble())
            .reduce((a, b) => a < b ? a : b);

    final List<String> images = currentProduct.imageUrls.isNotEmpty
        ? currentProduct.imageUrls
        : (currentProduct.imageUrl.isNotEmpty ? [currentProduct.imageUrl] : []);

    return Scaffold(
      appBar: _buildAppBar(context, currentProduct),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: RefreshIndicator(
            onRefresh: () => controller.fetchHistory(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: AppTheme.paddingM,
                vertical: AppTheme.paddingS,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.isLoadingProduct)
                    const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
                  else ...[
                    ImageGallery(images: images, isDarkMode: isDarkMode),
                    SizedBox(height: AppTheme.paddingL),
                    ProductInfoHeader(
                      productName: currentProduct.productName,
                      sellerName: currentProduct.sellerName,
                      siteName: currentProduct.siteName,
                    ),
                    SizedBox(height: AppTheme.paddingL),
                    PriceComparisonSection(
                      currentPrice: currentProduct.currentPrice,
                      targetPrice: currentProduct.targetPrice,
                      lowestPrice: lowestPrice,
                    ),
                    SizedBox(height: AppTheme.paddingL),
                    _buildHistoryTitle(context),
                    SizedBox(height: AppTheme.paddingM),
                    PriceHistoryList(history: state.history, isLoading: state.isLoadingHistory),
                    SizedBox(height: AppTheme.paddingL),
                    ProductDetailActions(
                      onGoToStore: () => _launchUrl(context, currentProduct.productUrl),
                      onUpdateTarget: () => _showUpdatePriceDialog(context, currentProduct, controller),
                      onStopTracking: () => _showDeleteConfirmDialog(context, ref, currentProduct),
                    ),
                  ],
                  SizedBox(height: AppTheme.paddingXL),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, ProductModel product) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        onPressed: () => context.pop(),
      ),
      title: Text(
        "product.detail_title".tr(),
        style: GoogleFonts.poppins(
          fontSize: AppResponsive.scaleFont(context, 18),
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.share_outlined),
          onPressed: () => _shareProduct(context, product),
        ),
      ],
    );
  }

  Widget _buildHistoryTitle(BuildContext context) {
    return Text(
      "product.price_history".tr(),
      style: GoogleFonts.poppins(
        fontSize: AppResponsive.scaleFont(context, 16),
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    if (urlString.isEmpty) return;
    final uri = Uri.parse(urlString.startsWith('http') ? urlString : 'https://$urlString');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) ToastHelper.error(context, 'Hata: $e');
    }
  }

  Future<void> _shareProduct(BuildContext context, ProductModel product) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: "product.share_msg".tr(namedArgs: {
            'name': product.productName,
            'price': product.currentPrice.toString(),
            'url': product.productUrl,
          }),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ToastHelper.error(
          context,
          "common.error_prefix".tr(namedArgs: {'error': e.toString()}),
        );
      }
    }
  }

  void _showUpdatePriceDialog(BuildContext context, ProductModel product, ProductDetailController controller) {
    final initialValue = NumberFormat.currency(locale: 'tr_TR', symbol: '', decimalDigits: 0).format(product.targetPrice).trim();
    AppDialogs.showInputDialog(
      context: context,
      title: "product.update_target".tr(),
      labelText: "product.target_label_tl".tr(),
      initialValue: initialValue,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [PriceInputFormatter()],
      onConfirm: (val) async {
        final newPrice = PriceUtils.parseTurkishPrice(val);
        if (newPrice != null && newPrice > 0) {
          final success = await controller.updateTargetPrice(product.trackId, newPrice);
          if (context.mounted) {
            success ? ToastHelper.success(context, "common.updated".tr()) : ToastHelper.error(context, "common.failed".tr());
          }
        }
      },
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, WidgetRef ref, ProductModel product) {
    AppDialogs.showConfirmDialog(
      context: context,
      title: "product.stop_tracking".tr(),
      content: "product.stop_tracking_confirm".tr(),
      confirmText: "product.yes_stop".tr(),
      confirmColor: AppTheme.errorRed,
      icon: Icons.delete_forever_rounded,
      onConfirm: () async {
        final success = await ref.read(productProvider.notifier).deleteProduct(product.trackId);
        if (context.mounted && success) {
          ToastHelper.error(context, "common.deleted".tr());
          context.pop();
        }
      },
    );
  }
}
