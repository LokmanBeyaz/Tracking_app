import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart'; // YENİ EKLENDİ: Sayfa geçişi için gerekli
import '../models/product_model.dart';

import '../core/app_theme.dart';
import '../core/app_responsive.dart';
import '../utils/date_utils_helper.dart';
import '../utils/price_utils.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // İndirim var mı?
    final isDiscount = product.currentPrice < product.targetPrice;
    final isStale = DateUtilsHelper.isStale(product.lastUpdated);
    final isRecentChange = product.priceLastChangedAt != null &&
        DateTime.now().difference(product.priceLastChangedAt!).inHours < 24;

    return GestureDetector(
      onTap: () {
        context.push('/product-detail', extra: product);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: AppTheme.paddingM),
        padding: EdgeInsets.all(AppTheme.paddingS),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          boxShadow: isDarkMode ? [] : AppTheme.cardShadow,
        ),
        child: Column(
          children: [
            Row(
              children: [
                // 1. RESİM ALANI (Kare ve Köşeleri Yuvarlak)
                Container(
                  width: AppResponsive.scaleSpacing(context, 70),
                  height: AppResponsive.scaleSpacing(context, 70),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(AppTheme.radiusS),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    child: Image.network(
                      product.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.image_not_supported,
                          color: Colors.grey,
                        );
                      },
                    ),
                  ),
                ),

                SizedBox(width: AppTheme.paddingM),

                // 2. ORTA BİLGİ ALANI
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: AppResponsive.scaleFont(context, 14),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.sellerName.isNotEmpty 
                          ? "${product.sellerName} - ${product.siteName}" 
                          : product.siteName,
                        style: GoogleFonts.poppins(
                          fontSize: AppResponsive.scaleFont(context, 11),
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        PriceUtils.formatPrice(product.currentPrice),
                        style: GoogleFonts.poppins(
                          fontSize: AppResponsive.scaleFont(context, 18),
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),

                // 3. SAĞ TARAF (DURUM BUTONU)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDiscount
                            ? AppTheme.secondaryGreen.withValues(alpha: 0.15)
                            : Colors.grey.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusS),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isDiscount)
                            Icon(
                              Icons.arrow_downward,
                              size: 14,
                              color: AppTheme.secondaryGreen,
                            ),
                          const SizedBox(width: 4),
                          Text(
                            isDiscount
                                ? "product.status_dropped".tr()
                                : (isRecentChange 
                                    ? "product.status_updated".tr() 
                                    : "product.status_stable".tr()),
                            style: GoogleFonts.poppins(
                              fontSize: AppResponsive.scaleFont(context, 12),
                              fontWeight: FontWeight.bold,
                              color: isDiscount
                                  ? AppTheme.secondaryGreen
                                  : (isRecentChange ? AppTheme.primaryBlue : Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isStale)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, right: 4),
                        child: Icon(
                          Icons.history_toggle_off,
                          size: 16,
                          color: Colors.orange.withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
              ],
            ),

            // 4. ALT BİLGİ (GÜNCELLEME ZAMANI)
            const Divider(height: 16, thickness: 0.5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.update,
                      size: 12,
                      color: Colors.grey.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      product.priceLastChangedAt != null
                          ? DateUtilsHelper.formatRelativeTime(product.priceLastChangedAt)
                          : "product.tracking_started".tr(namedArgs: {
                              'date': DateFormat('dd.MM.yyyy').format(product.createdAt ?? DateTime.now()),
                            }),
                      style: GoogleFonts.poppins(
                        fontSize: AppResponsive.scaleFont(context, 10),
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                Text(
                  "product.target_prefix".tr(
                    namedArgs: {
                      'price': PriceUtils.formatPrice(product.targetPrice),
                    },
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: AppResponsive.scaleFont(context, 10),
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
