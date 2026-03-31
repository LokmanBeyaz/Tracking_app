import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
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

  @override
  void initState() {
    super.initState();
    _fetchHistory();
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
        "Şu ürüne bir bak: ${widget.product.productName}\n\n"
        "Güncel Fiyat: ${widget.product.currentPrice} TL\n\n"
        "Ürün Linki: ${widget.product.productUrl}",
      );
    } catch (e) {
      if (context.mounted) {
        ToastHelper.error(context, 'Hata: $e');
      }
    }
  }

  // HEDEF FİYAT GÜNCELLEME DİYALOĞU
  void _showUpdatePriceDialog(BuildContext context) {
    AppDialogs.showInputDialog(
      context: context,
      title: "Hedefi Güncelle",
      labelText: "Yeni Hedef Fiyat (TL)",
      initialValue: widget.product.targetPrice.toString(),
      keyboardType: TextInputType.number,
      onConfirm: (val) async {
        final newPriceStr = val.replaceAll(',', '.');
        final newPrice = double.tryParse(newPriceStr);
        if (newPrice != null && newPrice > 0) {
          final success = await ref
              .read(productProvider.notifier)
              .updateTargetPrice(widget.product.trackId, newPrice);
          if (mounted) {
            if (success) {
              ToastHelper.success(context, "Güncellendi!");
            } else {
              ToastHelper.error(context, "Başarısız!");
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
      title: "Takibi Durdur",
      content: "Bu ürünü silmek istediğinize emin misiniz? Fiyat geçmişi de silinecektir.",
      confirmText: "Evet, Durdur",
      confirmColor: AppTheme.errorRed,
      icon: Icons.delete_forever_rounded,
      onConfirm: () async {
        final success = await ref
            .read(productProvider.notifier)
            .deleteProduct(widget.product.trackId);
        if (mounted && success) {
          ToastHelper.error(context, "Silindi.");
          context.pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');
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
          "Ürün Detayı",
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
                  ImageGallery(images: images, isDarkMode: isDarkMode),
                  SizedBox(height: AppTheme.paddingL),
                  ProductInfoHeader(
                    productName: product.productName,
                    sellerName: product.sellerName,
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
                        "Fiyat Geçmişi",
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
                        "Henüz fiyat değişimi yok.",
                        style: GoogleFonts.poppins(color: Colors.grey),
                      ),
                    )
                  else
                    ..._history.map((h) {
                      final date = DateTime.parse(h['ChangeDate']);
                      final isUp = _history.indexOf(h) < _history.length - 1 &&
                          (h['Price'] as num) >
                              (_history[_history.indexOf(h) + 1]['Price'] as num);

                      return PriceHistoryItem(
                        date: DateFormat('dd MMMM yyyy', 'tr_TR').format(date),
                        time: DateFormat('HH:mm').format(date),
                        price: currencyFormat.format(h['Price']),
                        isUp: isUp,
                      );
                    }),
                  SizedBox(height: AppTheme.paddingL),
                  ProductDetailActions(
                    onGoToStore: () => _launchUrl(context, product.productUrl),
                    onUpdateTarget: () => _showUpdatePriceDialog(context),
                    onStopTracking: () => _showDeleteConfirmDialog(context),
                  ),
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
