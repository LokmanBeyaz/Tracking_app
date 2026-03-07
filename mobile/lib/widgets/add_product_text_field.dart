import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/price_input_formatter.dart';

class AddProductTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final Color color;
  final bool isPrice;
  final bool isLoading;

  const AddProductTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    required this.color,
    this.isPrice = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: controller,
        enabled: !isLoading,
        keyboardType: isPrice ? TextInputType.number : TextInputType.url,
        inputFormatters: isPrice
            ? [FilteringTextInputFormatter.digitsOnly, PriceInputFormatter()]
            : [],
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: color),
          suffixText: isPrice ? "TL  " : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}
