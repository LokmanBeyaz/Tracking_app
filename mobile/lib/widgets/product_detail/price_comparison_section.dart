import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return Row(
      children: [
        Expanded(
          child: PriceBox(
            title: "MEVCUT",
            price: currencyFormat.format(currentPrice),
            isPrimary: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PriceBox(
            title: "HEDEF",
            price: currencyFormat.format(targetPrice),
            isPrimary: false,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PriceBox(
            title: "EN DÜŞÜK",
            price: currencyFormat.format(lowestPrice),
            isPrimary: false,
          ),
        ),
      ],
    );
  }
}
