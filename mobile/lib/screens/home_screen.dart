import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/add_product_sheet.dart';
import '../widgets/product_search_delegate.dart';
import '../widgets/home/home_app_bar.dart';
import '../widgets/home/savings_card.dart';
import '../utils/dialog_helper.dart';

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

  void _handleLogout() async {
    DialogHelper.showLogoutDialog(
      context: context,
      onConfirm: () async {
        await ref.read(authProvider.notifier).logout();
      },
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
        onLogoutPressed: _handleLogout,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProductSheet,
        backgroundColor: const Color(0xFF4E6AFF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async =>
            await ref.read(productProvider.notifier).loadProducts(),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SavingsCard(totalSavings: totalSavings),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Takip Listesi",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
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
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: productState.products.length,
                itemBuilder: (context, index) =>
                    ProductCard(product: productState.products[index]),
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
