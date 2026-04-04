import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tracking_app/utils/price_utils.dart';
import 'package:tracking_app/widgets/product_detail/price_history_item.dart';

class PriceHistoryList extends StatelessWidget {
  final List<Map<String, dynamic>> history;
  final bool isLoading;

  const PriceHistoryList({
    super.key,
    required this.history,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (history.isEmpty) {
      return Center(
        child: Text(
          "product.no_history".tr(),
          style: GoogleFonts.poppins(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: List.generate(history.length, (index) {
        final h = history[index];
        final dateStr = h['ChangeDate'] ?? h['changeDate'] ?? h['RecordDate'] ?? h['recordDate'];
        if (dateStr == null) return const SizedBox.shrink();

        final date = DateTime.parse(dateStr);
        final price = (h['Price'] ?? h['price'] ?? 0).toDouble();

        bool? isUp;
        if (index < history.length - 1) {
          final nextPrice = (history[index + 1]['Price'] ?? history[index + 1]['price'] ?? 0).toDouble();
          isUp = price > nextPrice;
        }

        return PriceHistoryItem(
          date: DateFormat('dd MMMM yyyy', context.locale.toString()).format(date),
          time: DateFormat('HH:mm').format(date),
          price: PriceUtils.formatPrice(price),
          isUp: isUp ?? false,
        );
      }),
    );
  }
}
