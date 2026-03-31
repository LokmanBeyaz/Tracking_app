import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product_model.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/add_product_sheet.dart';
import '../widgets/product_search_delegate.dart';
import '../widgets/home/home_app_bar.dart';
import '../widgets/home/savings_card.dart';

import '../core/app_theme.dart';
import '../core/app_responsive.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productProvider.notifier).loadProducts();
    });
  }

  void _showAddProductSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => const AddProductSheet(),
    );
  }

  void _handleSearch(List<ProductModel> products) {
    showSearch(context: context, delegate: ProductSearchDelegate(products));
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);

    double totalSavings = 0;
    for (var p in productState.products) {
      if (p.currentPrice < p.targetPrice) {
        totalSavings += (p.targetPrice - p.currentPrice);
      }
    }

    return Scaffold(
      appBar: HomeAppBar(
        onSearchPressed: () => _handleSearch(productState.products),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProductSheet,
        backgroundColor: AppTheme.primaryBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async =>
            await ref.read(productProvider.notifier).loadProducts(),
        child: ListView(
          padding: EdgeInsets.all(AppTheme.paddingM),
          children: [
            SavingsCard(totalSavings: totalSavings),
            SizedBox(height: AppTheme.paddingL),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Takip Listesi",
                  style: GoogleFonts.poppins(
                    fontSize: AppResponsive.scaleFont(context, 18),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppTheme.paddingS),
            if (productState.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (productState.products.isEmpty)
              _buildEmptyState()
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  if (width > 800) { // Geniş ekranlarda 2-3 sütun
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: productState.products.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2.2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemBuilder: (context, index) =>
                          ProductCard(product: productState.products[index]),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: productState.products.length,
                    itemBuilder: (context, index) =>
                        ProductCard(product: productState.products[index]),
                  );
                },
              ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(
            Icons.add_shopping_cart,
            size: 60,
            color: Colors.grey.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 10),
          Text(
            "Henüz ürün eklenmedi.",
            style: GoogleFonts.poppins(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
