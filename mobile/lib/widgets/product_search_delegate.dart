import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/product_model.dart';
import 'product_card.dart';

class ProductSearchDelegate extends SearchDelegate {
  final List<ProductModel> products;

  ProductSearchDelegate(this.products);

  @override
  String get searchFieldLabel => 'search.hint'.tr();

  @override
  TextStyle? get searchFieldStyle => GoogleFonts.poppins(fontSize: 14);

  // Sağ üstteki çarpı (temizle) butonu
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear, size: 18),
        onPressed: () => query = '', // Yazıyı temizle
      ),
    ];
  }

  // Sol üstteki geri butonu
  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
      onPressed: () => close(context, null), // Aramayı kapat
    );
  }

  // Arama sonucunda gösterilecek liste
  @override
  Widget buildResults(BuildContext context) {
    return _buildList();
  }

  // Yazı yazılırken canlı olarak gösterilecek liste
  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildList();
  }

  Widget _buildList() {
    // Yazılan metne göre ürünleri filtrele (küçük harfe çevirerek)
    final filteredList = products.where((product) {
      return product.productName.toLowerCase().contains(query.toLowerCase());
    }).toList();

    if (filteredList.isEmpty) {
      return Center(
        child: Text(
          "search.no_results".tr(),
          style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        // Tıklanabilir ProductCard
        return ProductCard(product: filteredList[index]);
      },
    );
  }
}
