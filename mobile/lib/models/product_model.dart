class ProductModel {
  final int trackId;
  final int productId; // Ürünün genel ID'si (Geçmiş için gerekli)
  final String productName;
  final String sellerName; // Satıcı adı (Trendyol, Hepsiburada vb.)
  final double currentPrice;
  final double targetPrice;
  final String imageUrl;
  final List<String> imageUrls; // Çoklu görsel listesi
  final String productUrl;
  final String status;
  final DateTime? lastUpdated;

  ProductModel({
    required this.trackId,
    required this.productId,
    required this.productName,
    required this.sellerName,
    required this.currentPrice,
    required this.targetPrice,
    required this.imageUrl,
    required this.imageUrls,
    required this.productUrl,
    required this.status,
    this.lastUpdated,
  });

  // JSON'dan Dart Objesine çevirme (Backend PascalCase gönderiyor)
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // ImageURLs JSON string olarak geliyor: '["url1","url2"]'
    List<String> parsedImages = [];
    final rawImages = json['ImageURLs'];
    if (rawImages != null && rawImages is String && rawImages.isNotEmpty) {
      try {
        final decoded = rawImages
            .replaceAll('[', '')
            .replaceAll(']', '')
            .split(',')
            .map((s) => s.trim().replaceAll('"', ''))
            .where((s) => s.isNotEmpty && s.startsWith('http'))
            .toList();
        parsedImages = decoded;
      } catch (_) {}
    }

    final mainImage = json['ImageURL'] ?? '';
    // Kapak resmi listedeyse onu öne al, yoksa başa ekle
    if (mainImage.isNotEmpty && !parsedImages.contains(mainImage)) {
      parsedImages.insert(0, mainImage);
    }

    // Tarih ayrıştırma
    DateTime? updatedDate;
    if (json['LastUpdated'] != null) {
      updatedDate = DateTime.tryParse(json['LastUpdated'].toString());
    }

    return ProductModel(
      trackId: json['TrackID'] ?? 0,
      productId: json['productId'] ?? 0,
      productName: json['ProductName'] ?? 'İsimsiz Ürün',
      sellerName: json['SellerName'] ?? 'Bilinmeyen Satıcı',
      currentPrice: (json['CurrentPrice'] ?? 0).toDouble(),
      targetPrice: (json['TargetPrice'] ?? 0).toDouble(),
      imageUrl: mainImage.isNotEmpty
          ? mainImage
          : (parsedImages.isNotEmpty ? parsedImages[0] : ''),
      imageUrls: parsedImages.isNotEmpty
          ? parsedImages
          : (mainImage.isNotEmpty ? [mainImage] : []),
      productUrl: json['ProductURL'] ?? '',
      status: json['Status'] ?? 'Tracking',
      lastUpdated: updatedDate,
    );
  }
}
