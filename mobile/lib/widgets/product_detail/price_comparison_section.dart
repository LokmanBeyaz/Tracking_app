import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../utils/price_utils.dart';
import 'price_box.dart';

class PriceComparisonSection extends StatelessWidget {
  final double currentPrice;
  final double targetPrice;
  final double lowestPrice;

  const PriceComparisonSection({
    super.key,
    required this.currentPrice,
    required this.targetPrice,
    required this.lowestPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PriceBox(
            title: "product.cur_price".tr(),
            price: PriceUtils.formatPrice(currentPrice),
            isPrimary: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PriceBox(
            title: "product.tgt_price".tr(),
            price: PriceUtils.formatPrice(targetPrice),
            isPrimary: false,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PriceBox(
            title: "product.low_price".tr(),
            price: PriceUtils.formatPrice(lowestPrice),
            isPrimary: false,
          ),
        ),
      ],
    );
  }
}
