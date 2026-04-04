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
  final DateTime? priceLastChangedAt;
  final DateTime? createdAt;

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
    this.priceLastChangedAt,
    this.createdAt,
  });

  String get siteName {
    try {
      final host = Uri.parse(productUrl).host.toLowerCase();
      if (host.contains('trendyol')) return 'Trendyol';
      if (host.contains('hepsiburada')) return 'Hepsiburada';
      if (host.contains('amazon')) return 'Amazon';
      if (host.contains('n11')) return 'N11';
      if (host.contains('pazarama')) return 'Pazarama';
      if (host.contains('cimri')) return 'Cimri';
      if (host.contains('akakce')) return 'Akakçe';
      return host.replaceAll('www.', '').split('.').first.toUpperCase();
    } catch (_) {
      return '';
    }
  }

  // JSON'dan Dart Objesine çevirme (Backend PascalCase gönderiyor)
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    List<String> parsedImages = [];
    final rawImages = json['ImageURLs'];

    // Placeholder filtre listesi (Backend'e paralel)
    bool isPlaceholder(String url) {
      final low = url.toLowerCase();
      return low.contains('no-image') || 
             low.contains('placeholder') || 
             low.contains('gorsel-yok') ||
             low.contains('image-not-found');
    }

    // URL Normalizasyonu (Query string temizleme — karşılaştırma için)
    String normalizeUrl(String url) {
      if (url.isEmpty) return '';
      try {
        final uri = Uri.parse(url);
        // Amazon/Vatan gibi sitelerde query paramlar genellikle boyuttur.
        // Karşılaştırma için bunları temizliyoruz ama orijinal URL'yi saklıyoruz.
        return "${uri.scheme}://${uri.host}${uri.path}";
      } catch (_) {
        return url.split('?').first;
      }
    }

    if (rawImages != null && rawImages is String && rawImages.isNotEmpty) {
      try {
        final cleanJson = rawImages.trim();
        if (cleanJson.startsWith('[') && cleanJson.endsWith(']')) {
           final items = cleanJson
              .substring(1, cleanJson.length - 1)
              .split(',')
              .map((e) => e.trim().replaceAll('"', ''))
              .where((e) => e.isNotEmpty && e.startsWith('http') && !isPlaceholder(e))
              .toList();
           
           // Tekilleştirme mantığı
           final Set<String> normalizedSet = {};
           for (var img in items) {
             final norm = normalizeUrl(img);
             if (norm.isNotEmpty && !normalizedSet.contains(norm)) {
               normalizedSet.add(norm);
               parsedImages.add(img);
             }
           }
        }
      } catch (_) {}
    }

    String mainImage = json['ImageURL'] ?? '';
    if (mainImage.isNotEmpty && isPlaceholder(mainImage)) {
      mainImage = '';
    }

    // Kapak resmi listede (normalize edilmiş haliyle) yoksa başa ekle
    if (mainImage.isNotEmpty) {
      final mainNorm = normalizeUrl(mainImage);
      bool alreadyExists = parsedImages.any((img) => normalizeUrl(img) == mainNorm);
      
      if (!alreadyExists) {
        parsedImages.insert(0, mainImage);
      } else {
        // Eğer varsa ama kapak resmi ilk sırada değilse, onu ilk sıraya taşı
        int index = parsedImages.indexWhere((img) => normalizeUrl(img) == mainNorm);
        if (index > 0) {
          final existing = parsedImages.removeAt(index);
          parsedImages.insert(0, existing);
        }
      }
    }

    // Tarih ayrıştırma
    DateTime? updatedDate;
    if (json['LastUpdated'] != null) {
      updatedDate = DateTime.tryParse(json['LastUpdated'].toString());
    }

    DateTime? priceChangedDate;
    if (json['PriceLastChangedAt'] != null) {
      priceChangedDate = DateTime.tryParse(json['PriceLastChangedAt'].toString());
    }

    DateTime? additionDate;
    if (json['CreatedAt'] != null) {
      additionDate = DateTime.tryParse(json['CreatedAt'].toString());
    }

    String rawSeller = json['SellerName'] ?? json['sellerName'] ?? '';
    if (rawSeller == 'Bilinmeyen Satıcı' || rawSeller == 'Bilinmiyor') {
      rawSeller = '';
    }

    return ProductModel(
      trackId: json['TrackID'] ?? json['trackId'] ?? 0,
      productId: json['ProductID'] ?? json['productId'] ?? 0,
      productName: json['ProductName'] ?? json['productName'] ?? 'İsimsiz Ürün',
      sellerName: rawSeller,
      currentPrice: (json['CurrentPrice'] ?? json['currentPrice'] ?? 0).toDouble(),
      targetPrice: (json['TargetPrice'] ?? json['targetPrice'] ?? 0).toDouble(),
      imageUrl: mainImage.isNotEmpty
          ? mainImage
          : (parsedImages.isNotEmpty ? parsedImages[0] : ''),
      imageUrls: parsedImages.isNotEmpty
          ? parsedImages
          : (mainImage.isNotEmpty ? [mainImage] : []),
      productUrl: json['ProductURL'] ?? json['productUrl'] ?? '',
      status: json['Status'] ?? json['status'] ?? 'Tracking',
      lastUpdated: updatedDate,
      priceLastChangedAt: priceChangedDate,
      createdAt: additionDate,
    );
  }

  // --- MODEL YARDIMCILARI ---
  
  ProductModel copyWith({
    double? targetPrice,
    String? status,
    DateTime? lastUpdated,
    DateTime? priceLastChangedAt,
  }) {
    return ProductModel(
      trackId: trackId,
      productId: productId,
      productName: productName,
      sellerName: sellerName,
      currentPrice: currentPrice,
      targetPrice: targetPrice ?? this.targetPrice,
      imageUrl: imageUrl,
      imageUrls: imageUrls,
      productUrl: productUrl,
      status: status ?? this.status,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      priceLastChangedAt: priceLastChangedAt ?? this.priceLastChangedAt,
      createdAt: createdAt,
    );
  }
}
