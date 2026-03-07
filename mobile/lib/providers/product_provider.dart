import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:tracking_app/providers/auth_provider.dart';
import 'package:tracking_app/services/product_service.dart';
import 'package:tracking_app/utils/app_logger.dart';

final productServiceProvider = Provider((ref) => ProductService());

class ProductState {
  final bool isLoading;
  final List<ProductModel> products;
  final String? error;

  ProductState({this.isLoading = false, this.products = const [], this.error});

  ProductState copyWith({
    bool? isLoading,
    List<ProductModel>? products,
    String? error,
  }) {
    return ProductState(
      isLoading: isLoading ?? this.isLoading,
      products: products ?? this.products,
      error: error,
    );
  }
}

class ProductController extends StateNotifier<ProductState> {
  final ProductService _service;
  final String? _token;

  ProductController(this._service, this._token) : super(ProductState()) {
    loadProducts();
  }

  Future<void> loadProducts() async {
    if (_token == null) {
      AppLogger.info('ProductController', 'loadProducts skipped — no token');
      return;
    }
    final stopwatch = Stopwatch()..start();
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _service.getMyList(_token);
      stopwatch.stop();
      AppLogger.event('products_loaded', {'count': list.length});
      AppLogger.perf('load_products_api', stopwatch.elapsedMilliseconds);
      state = state.copyWith(isLoading: false, products: list);
    } catch (e) {
      stopwatch.stop();
      AppLogger.error('load_products', e.toString());
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<String?> addProduct(String url, double targetPrice) async {
    if (_token == null) return 'Oturum bulunamadı';
    AppLogger.event('add_product_attempt', {
      'url': url,
      'targetPrice': targetPrice,
    });
    try {
      final resultMessage = await _service.trackProduct(
        _token,
        url,
        targetPrice,
      );
      if (resultMessage == 'SUCCESS') {
        AppLogger.event('add_product_success', {
          'url': url,
          'targetPrice': targetPrice,
        });
        await loadProducts();
        return null;
      } else {
        AppLogger.error('add_product', resultMessage);
        return resultMessage;
      }
    } catch (e) {
      AppLogger.error('add_product', e.toString());
      return 'İşlem sırasında bir hata oluştu.';
    }
  }

  Future<bool> updateTargetPrice(int trackId, double newPrice) async {
    if (_token == null) return false;
    AppLogger.event('update_target_price', {
      'trackId': trackId,
      'newPrice': newPrice,
    });
    try {
      final success = await _service.updateTargetPrice(
        _token,
        trackId,
        newPrice,
      );
      if (success) await loadProducts();
      return success;
    } catch (e) {
      AppLogger.error('update_target_price', e.toString());
      return false;
    }
  }

  Future<bool> deleteProduct(int trackId) async {
    if (_token == null) return false;
    AppLogger.event('delete_product', {'trackId': trackId});
    try {
      final success = await _service.deleteProduct(_token, trackId);
      if (success) {
        AppLogger.event('delete_product_success', {'trackId': trackId});
        await loadProducts();
      }
      return success;
    } catch (e) {
      AppLogger.error('delete_product', e.toString());
      return false;
    }
  }
}

final productProvider = StateNotifierProvider<ProductController, ProductState>((
  ref,
) {
  final service = ref.watch(productServiceProvider);
  final authState = ref.watch(authProvider);
  return ProductController(service, authState.token);
});
