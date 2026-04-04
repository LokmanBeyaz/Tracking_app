import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:tracking_app/providers/auth_provider.dart';
import 'package:tracking_app/providers/product_provider.dart';

class ProductDetailState {
  final bool isLoadingProduct;
  final bool isLoadingHistory;
  final ProductModel product;
  final List<Map<String, dynamic>> history;
  final String? error;

  ProductDetailState({
    required this.product,
    this.isLoadingProduct = false,
    this.isLoadingHistory = true,
    this.history = const [],
    this.error,
  });

  ProductDetailState copyWith({
    ProductModel? product,
    bool? isLoadingProduct,
    bool? isLoadingHistory,
    List<Map<String, dynamic>>? history,
    String? error,
  }) {
    return ProductDetailState(
      product: product ?? this.product,
      isLoadingProduct: isLoadingProduct ?? this.isLoadingProduct,
      isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
      history: history ?? this.history,
      error: error,
    );
  }
}

class ProductDetailController extends StateNotifier<ProductDetailState> {
  final Ref _ref;
  final int _productId;

  ProductDetailController(this._ref, this._productId, ProductModel initialProduct)
      : super(ProductDetailState(product: initialProduct)) {
    _init();
  }

  void _init() {
    fetchProductIfNeeded();
    fetchHistory();
  }

  Future<void> fetchProductIfNeeded() async {
    if (state.product.productName != 'common.loading') return;

    final token = _ref.read(authProvider).token;
    if (token == null) return;

    state = state.copyWith(isLoadingProduct: true, error: null);
    try {
      final fullProduct = await _ref
          .read(productServiceProvider)
          .getProductDetail(token, _productId);
      state = state.copyWith(product: fullProduct, isLoadingProduct: false);
    } catch (e) {
      state = state.copyWith(isLoadingProduct: false, error: e.toString());
    }
  }

  Future<void> fetchHistory() async {
    final token = _ref.read(authProvider).token;
    if (token == null) return;

    state = state.copyWith(isLoadingHistory: true, error: null);
    try {
      final historyList = await _ref
          .read(productServiceProvider)
          .getPriceHistory(token, _productId);
      state = state.copyWith(history: historyList, isLoadingHistory: false);
    } catch (e) {
      state = state.copyWith(isLoadingHistory: false, error: e.toString());
    }
  }

  Future<bool> updateTargetPrice(int trackId, double newPrice) async {
    final success = await _ref
        .read(productProvider.notifier)
        .updateTargetPrice(trackId, newPrice);
    
    if (success) {
      state = state.copyWith(
        product: state.product.copyWith(targetPrice: newPrice),
      );
    }
    return success;
  }
}

final productDetailProvider = StateNotifierProvider.family<
    ProductDetailController, ProductDetailState, ProductModel>((ref, product) {
  return ProductDetailController(ref, product.productId, product);
});
