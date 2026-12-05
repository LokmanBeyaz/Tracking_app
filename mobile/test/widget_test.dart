import 'package:flutter_test/flutter_test.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:tracking_app/utils/price_utils.dart';

void main() {
  group('PriceUtils', () {
    test('parses Turkish and standard decimal price formats', () {
      expect(PriceUtils.parseTurkishPrice('39.490,50'), 39490.50);
      expect(PriceUtils.parseTurkishPrice('1.250,00'), 1250.0);
      expect(PriceUtils.parseTurkishPrice('15.500'), 15500.0);
      expect(PriceUtils.parseTurkishPrice('15.50'), 15.50);
      expect(PriceUtils.parseTurkishPrice(''), isNull);
      expect(PriceUtils.parseTurkishPrice(null), isNull);
    });

    test('formats numeric prices with TRY currency symbol', () {
      final formatted = PriceUtils.formatPrice(39999);
      expect(formatted, contains('₺'));
      expect(formatted, contains('39'));
    });
  });

  group('ProductModel', () {
    test('parses backend JSON payload, deduplicates images, and derives siteName', () {
      final product = ProductModel.fromJson({
        'TrackID': 10,
        'ProductID': 99,
        'ProductName': 'Sample Laptop',
        'SellerName': 'Bilinmeyen Satıcı',
        'CurrentPrice': 42999.5,
        'TargetPrice': 39000,
        'ImageURL': 'https://cdn.example.com/main.jpg?size=small',
        'ImageURLs':
            '["https://cdn.example.com/main.jpg?size=large", "https://cdn.example.com/side.jpg", "https://cdn.example.com/no-image.png"]',
        'ProductURL': 'https://www.amazon.com.tr/dp/B000EXAMPLE',
        'Status': 'Tracking',
      });

      expect(product.trackId, 10);
      expect(product.productId, 99);
      expect(product.sellerName, '');
      expect(product.siteName, 'Amazon');
      expect(product.currentPrice, 42999.5);
      expect(product.targetPrice, 39000.0);
      expect(product.imageUrls.length, 2);
      expect(product.imageUrls.first, contains('main.jpg'));
    });

    test('copyWith updates only requested fields', () {
      final product = ProductModel(
        trackId: 1,
        productId: 2,
        productName: 'Headphones',
        sellerName: 'Official Store',
        currentPrice: 2500,
        targetPrice: 2200,
        imageUrl: '',
        imageUrls: const [],
        productUrl: 'https://www.trendyol.com/item',
        status: 'Tracking',
      );

      final updated = product.copyWith(targetPrice: 1999, status: 'Reached');
      expect(updated.targetPrice, 1999);
      expect(updated.status, 'Reached');
      expect(updated.productName, 'Headphones');
      expect(updated.siteName, 'Trendyol');
    });
  });
}
