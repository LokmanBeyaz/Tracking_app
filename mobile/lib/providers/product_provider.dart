import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:tracking_app/providers/auth_provider.dart';
import 'package:tracking_app/services/product_service.dart';

// Servis Provider'ı
final productServiceProvider = Provider((ref) => ProductService());

// --- STATE (DURUM) ---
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

// --- CONTROLLER (MANTIK) ---
class ProductController extends StateNotifier<ProductState> {
  final ProductService _service;
  final String? _token; // Kullanıcının token'ı lazım

  ProductController(this._service, this._token) : super(ProductState()) {
    // Controller oluşturulduğu an verileri çekmeye çalış
    loadProducts();
  }

  // Listeyi Çek
  Future<void> loadProducts() async {
    if (_token == null) return; // Giriş yapılmamışsa çekme

    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _service.getMyList(_token);
      state = state.copyWith(isLoading: false, products: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }


  // --- ÜRÜN EKLE (Provider) ---
  Future<String?> addProduct(String url, double targetPrice) async {
    if (_token == null) return "Oturum bulunamadı";

    try {
      // Servisi çağır ve dönen string cevabı al
      final resultMessage = await _service.trackProduct(
        _token!,
        url,
        targetPrice,
      );

      if (resultMessage == "SUCCESS") {
        await loadProducts(); // Ekleme başarılıysa listeyi yenile
        return null; // null demek = Hata yok, her şey yolunda demektir.
      } else {
        // Eğer SUCCESS dönmediyse, backend'den gelen uyarı mesajını UI'a yolla
        return resultMessage;
      }
    } catch (e) {
      return "İşlem sırasında bir hata oluştu.";
    }
  }

  // Hedef Fiyatı Güncelle
  Future<bool> updateTargetPrice(int trackId, double newPrice) async {
    if (_token == null) return false;
    try {
      final success = await _service.updateTargetPrice(
        _token!,
        trackId,
        newPrice,
      );
      if (success) {
        await loadProducts(); // Listeyi yenile
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  // Ürünü Sil
  Future<bool> deleteProduct(int trackId) async {
    if (_token == null) return false;
    try {
      final success = await _service.deleteProduct(_token!, trackId);
      if (success) {
        await loadProducts(); // Listeyi yenile
      }
      return success;
    } catch (e) {
      return false;
    }
  }
}

// --- ANA PROVIDER ---
final productProvider = StateNotifierProvider<ProductController, ProductState>((
  ref,
) {
  final service = ref.watch(productServiceProvider);
  // Auth provider'dan token'ı alıyoruz. Token değişirse burası da güncellenir.
  final authState = ref.watch(authProvider);

  return ProductController(service, authState.token);
});
