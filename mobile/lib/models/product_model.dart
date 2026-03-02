class ProductModel {
  final int trackId;
  final String productName;
  final double currentPrice;
  final double targetPrice;
  final String imageUrl;
  final List<String> imageUrls; // Çoklu görsel listesi
  final String productUrl;
  final String status;

  ProductModel({
    required this.trackId,
    required this.productName,
    required this.currentPrice,
    required this.targetPrice,
    required this.imageUrl,
    required this.imageUrls,
    required this.productUrl,
    required this.status,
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

    return ProductModel(
      trackId: json['TrackID'] ?? 0,
      productName: json['ProductName'] ?? 'İsimsiz Ürün',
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
    );
  }
}
