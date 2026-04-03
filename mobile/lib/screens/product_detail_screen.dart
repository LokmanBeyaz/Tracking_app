import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/auth_provider.dart';
import '../models/product_model.dart';
import '../providers/product_provider.dart';
import '../widgets/product_detail/image_gallery.dart';
import '../widgets/product_detail/product_info_header.dart';
import '../widgets/product_detail/price_comparison_section.dart';
import '../widgets/product_detail/product_detail_actions.dart';
import '../widgets/product_detail/price_history_item.dart';
import '../utils/toast_helper.dart';
import '../utils/app_dialogs.dart';

import '../core/app_theme.dart';
import '../core/app_responsive.dart';
import '../utils/price_utils.dart';
import '../utils/price_input_formatter.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  List<Map<String, dynamic>> _history = [];
  bool _isLoadingHistory = true;
  bool _isLoadingProduct = false;
  late ProductModel _currentProduct;

  @override
  void initState() {
    super.initState();
    _currentProduct = widget.product;
    _checkAndFetchProduct();
    _fetchHistory();
  }

  Future<void> _checkAndFetchProduct() async {
    if (_currentProduct.productName == 'common.loading'.tr()) {
      final token = ref.read(authProvider).token;
      if (token == null) return;

      setState(() => _isLoadingProduct = true);
      try {
        final fullProduct = await ref
            .read(productServiceProvider)
            .getProductDetail(token, _currentProduct.productId);
        if (mounted) {
          setState(() {
            _currentProduct = fullProduct;
            _isLoadingProduct = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoadingProduct = false);
          ToastHelper.error(context, "product.error_loading_detail".tr());
        }
      }
    }
  }

  Future<void> _fetchHistory() async {
    final token = ref.read(authProvider).token;
    if (token == null) return;

    final history = await ref
        .read(productServiceProvider)
        .getPriceHistory(token, widget.product.productId);

    if (mounted) {
      setState(() {
        _history = history;
        _isLoadingHistory = false;
      });
    }
  }

  // LİNKİ TARAYICIDA AÇMA
  Future<void> _launchUrl(BuildContext context, String urlString) async {
    if (urlString.isEmpty) return;
    if (!urlString.startsWith('http://') && !urlString.startsWith('https://')) {
      urlString = 'https://$urlString';
    }
    try {
      await launchUrl(
        Uri.parse(urlString),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      if (context.mounted) {
        ToastHelper.error(context, 'Hata: $e');
      }
    }
  }

  // PAYLAŞMA
  void _shareProduct(BuildContext context) async {
    try {
      await Share.share(
        "product.share_msg".tr(namedArgs: {
          'name': widget.product.productName,
          'price': widget.product.currentPrice.toString(),
          'url': widget.product.productUrl,
        }),
      );
    } catch (e) {
      if (context.mounted) {
        ToastHelper.error(context, "common.error_prefix".tr(namedArgs: {'error': e.toString()}));
      }
    }
  }

  // HEDEF FİYAT GÜNCELLEME DİYALOĞU
  void _showUpdatePriceDialog(BuildContext context) {
    final initialValue = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '',
      decimalDigits: 2,
    ).format(widget.product.targetPrice).trim();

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
          final success = await ref
              .read(productProvider.notifier)
              .updateTargetPrice(widget.product.trackId, newPrice);
          if (mounted) {
            if (success) {
              ToastHelper.success(context, "common.updated".tr());
            } else {
              ToastHelper.error(context, "common.failed".tr());
            }
          }
        }
      },
    );
  }

  // SİLME DİYALOĞU
  void _showDeleteConfirmDialog(BuildContext context) {
    AppDialogs.showConfirmDialog(
      context: context,
      title: "product.stop_tracking".tr(),
      content: "product.stop_tracking_confirm".tr(),
      confirmText: "product.yes_stop".tr(),
      confirmColor: AppTheme.errorRed,
      icon: Icons.delete_forever_rounded,
      onConfirm: () async {
        final success = await ref
            .read(productProvider.notifier)
            .deleteProduct(widget.product.trackId);
        if (mounted && success) {
          ToastHelper.error(context, "common.deleted".tr());
          context.pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Güncellenmiş ürünü kullan
    var product = _currentProduct;

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final lowestPrice = _history.isEmpty
        ? product.currentPrice
        : _history
            .map((h) => (h['Price'] as num).toDouble())
            .reduce((a, b) => a < b ? a : b);

    final List<String> images = product.imageUrls.isNotEmpty
        ? product.imageUrls
        : (product.imageUrl.isNotEmpty ? [product.imageUrl] : []);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "product.detail_title".tr(),
          style: GoogleFonts.poppins(
            fontSize: AppResponsive.scaleFont(context, 18), 
            fontWeight: FontWeight.bold
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _shareProduct(context),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: RefreshIndicator(
            onRefresh: _fetchHistory,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: AppTheme.paddingM, 
                vertical: AppTheme.paddingS
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isLoadingProduct)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else ...[
                    ImageGallery(images: images, isDarkMode: isDarkMode),
                    SizedBox(height: AppTheme.paddingL),
                    ProductInfoHeader(
                      productName: product.productName,
                      sellerName: product.sellerName,
                      siteName: product.siteName,
                    ),
                    SizedBox(height: AppTheme.paddingL),
                    PriceComparisonSection(
                      currentPrice: product.currentPrice,
                      targetPrice: product.targetPrice,
                      lowestPrice: lowestPrice,
                    ),
                    SizedBox(height: AppTheme.paddingL),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "product.price_history".tr(),
                          style: GoogleFonts.poppins(
                            fontSize: AppResponsive.scaleFont(context, 16),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppTheme.paddingM),
                    if (_isLoadingHistory)
                      const Center(child: CircularProgressIndicator())
                    else if (_history.isEmpty)
                      Center(
                        child: Text(
                          "product.no_history".tr(),
                          style: GoogleFonts.poppins(color: Colors.grey),
                        ),
                      )
                    else
                      ...List.generate(_history.length, (index) {
                        final h = _history[index];
                        final dateStr = h['ChangeDate'] ?? h['changeDate'] ?? h['RecordDate'] ?? h['recordDate'];
                        if (dateStr == null) return const SizedBox.shrink();
                        
                        final date = DateTime.parse(dateStr);
                        final price = (h['Price'] ?? h['price'] ?? 0).toDouble();
                        
                        bool? isUp;
                        if (index < _history.length - 1) {
                          final nextPrice = (_history[index + 1]['Price'] ?? _history[index + 1]['price'] ?? 0).toDouble();
                          isUp = price > nextPrice;
                        }

                        return PriceHistoryItem(
                          date: DateFormat('dd MMMM yyyy', context.locale.toString()).format(date),
                          time: DateFormat('HH:mm').format(date),
                          price: PriceUtils.formatPrice(price),
                          isUp: isUp ?? false,
                        );
                      }),
                    SizedBox(height: AppTheme.paddingL),
                    ProductDetailActions(
                      onGoToStore: () => _launchUrl(context, product.productUrl),
                      onUpdateTarget: () => _showUpdatePriceDialog(context),
                      onStopTracking: () => _showDeleteConfirmDialog(context),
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
}
