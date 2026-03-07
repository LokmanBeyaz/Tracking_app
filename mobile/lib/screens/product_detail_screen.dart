import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../models/product_model.dart';
import '../providers/product_provider.dart';
import '../widgets/product_detail/image_gallery.dart';
import '../widgets/product_detail/price_box.dart';
import '../widgets/product_detail/price_history_item.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  // LİNKİ TARAYICIDA AÇMA
  Future<void> _launchUrl(BuildContext context, String urlString) async {
    if (urlString.isEmpty) return;
    if (!urlString.startsWith('http://') && !urlString.startsWith('https://')) {
      urlString = 'https://$urlString';
    }
    try {
      await launchUrl(
        Uri.parse(urlString),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // PAYLAŞMA
  void _shareProduct(BuildContext context) async {
    try {
      // ignore: deprecated_member_use
      await Share.share(
        "Şu ürüne bir bak: ${widget.product.productName}\n\n"
        "Güncel Fiyat: ${widget.product.currentPrice} TL\n\n"
        "Ürün Linki: ${widget.product.productUrl}",
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // HEDEF FİYAT GÜNCELLEME DİYALOĞU
  void _showUpdatePriceDialog(BuildContext context) {
    final TextEditingController priceController = TextEditingController(
      text: widget.product.targetPrice.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hedefi Güncelle"),
        content: TextField(
          controller: priceController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Yeni Hedef Fiyat (TL)",
            prefixIcon: Icon(Icons.attach_money),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text("Vazgeç", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              final newPriceStr = priceController.text.replaceAll(',', '.');
              final newPrice = double.tryParse(newPriceStr);
              if (newPrice != null && newPrice > 0) {
                final success = await ref
                    .read(productProvider.notifier)
                    .updateTargetPrice(widget.product.trackId, newPrice);
                if (context.mounted) {
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? "Güncellendi!" : "Başarısız!"),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4E6AFF),
              foregroundColor: Colors.white,
            ),
            child: const Text("Güncelle"),
          ),
        ],
      ),
    );
  }

  // SİLME DİYALOĞU
  void _showDeleteConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Takibi Durdur"),
        content: const Text("Bu ürünü silmek istediğinize emin misiniz?"),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text("Vazgeç", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              final success = await ref
                  .read(productProvider.notifier)
                  .deleteProduct(widget.product.trackId);
              if (context.mounted) {
                context.pop();
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Silindi."),
                      backgroundColor: Colors.red,
                    ),
                  );
                  context.pop();
                }
              }
            },
            child: const Text(
              "Evet, Durdur",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');
    final lowestPrice = product.currentPrice * 0.9;

    final List<String> images = product.imageUrls.isNotEmpty
        ? product.imageUrls
        : (product.imageUrl.isNotEmpty ? [product.imageUrl] : []);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "Ürün Detayı",
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _shareProduct(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GÖRSEL GALERİSİ
            ImageGallery(images: images, isDarkMode: isDarkMode),
            const SizedBox(height: 24),

            // BAŞLIK
            Text(
              "TEKNOLOJİ",
              style: GoogleFonts.poppins(
                color: const Color(0xFF4E6AFF),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.productName,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 24),

            // FİYAT KUTULARI
            Row(
              children: [
                Expanded(
                  child: PriceBox(
                    title: "MEVCUT",
                    price: currencyFormat.format(product.currentPrice),
                    isPrimary: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PriceBox(
                    title: "HEDEF",
                    price: currencyFormat.format(product.targetPrice),
                    isPrimary: false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PriceBox(
                    title: "EN DÜŞÜK",
                    price: currencyFormat.format(lowestPrice),
                    isPrimary: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // FİYAT GEÇMİŞİ
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Son Fiyat Değişimleri",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Tümünü Gör",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF4E6AFF),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PriceHistoryItem(
              date: "Bugün",
              time: "14:20",
              price: currencyFormat.format(product.currentPrice),
              isUp: false,
            ),
            PriceHistoryItem(
              date: "2 gün önce",
              time: "10:15",
              price: currencyFormat.format(product.currentPrice * 1.05),
              isUp: true,
            ),
            PriceHistoryItem(
              date: "5 gün önce",
              time: "18:45",
              price: currencyFormat.format(product.currentPrice * 1.1),
              isUp: true,
            ),
            const SizedBox(height: 32),

            // AKSİYON BUTONLARI
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () => _launchUrl(context, product.productUrl),
                icon: const Icon(Icons.open_in_new, color: Colors.white),
                label: Text(
                  "Mağazaya Git",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => _showUpdatePriceDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4E6AFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  "Hedefi Güncelle",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: () => _showDeleteConfirmDialog(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  "Takibi Durdur",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
