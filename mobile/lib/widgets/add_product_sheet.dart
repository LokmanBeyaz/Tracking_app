import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/product_provider.dart';
import '../utils/add_product_dialogs.dart';
import 'add_product_text_field.dart';
import 'add_product_components.dart';

class AddProductSheet extends ConsumerStatefulWidget {
  const AddProductSheet({super.key});

  @override
  ConsumerState<AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends ConsumerState<AddProductSheet> {
  final _urlController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _urlController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // Yükleme durumu

  void _submit() async {
    FocusScope.of(context).unfocus();

    final url = _urlController.text.trim();
    final cleanPriceStr = _priceController.text.replaceAll('.', '');

    if (url.isEmpty || cleanPriceStr.isEmpty) {
      AddProductDialogs.showErrorDialog(
        context: context,
        title: "Eksik Bilgi",
        message: "Lütfen tüm alanları doldurun.",
        icon: Icons.warning_amber_rounded,
        color: Colors.orange,
      );
      return;
    }

    if (!url.startsWith('http')) {
      AddProductDialogs.showErrorDialog(
        context: context,
        title: "Geçersiz Link",
        message: "Lütfen geçerli bir ürün linki yapıştırın.",
        icon: Icons.link_off,
        color: Colors.red,
      );
      return;
    }

    final targetPrice = double.tryParse(cleanPriceStr);

    // Yükleme durumunu başlat
    setState(() => _isLoading = true);

    // Backend isteği (Bu süreç artık 15-20 saniye sürecek şekilde ayarlandı)
    final errorMessage = await ref
        .read(productProvider.notifier)
        .addProduct(url, targetPrice!);

    if (mounted) {
      setState(() => _isLoading = false);

      if (errorMessage == null) {
        // BAŞARILI
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ürün başarıyla takibe alındı! 🎉'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        // HATA (0 TL veya Bot Engeli)
        AddProductDialogs.showErrorDialog(
          context: context,
          title: "İşlem Başarısız",
          message: errorMessage,
          icon: errorMessage.contains("zaten")
              ? Icons.info_outline
              : Icons.error_outline,
          color: errorMessage.contains("zaten") ? Colors.blue : Colors.red,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return PopScope(
      // Yükleme sırasında fiziksel geri tuşuyla çıkmayı engeller
      canPop: !_isLoading,
      child: Container(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: bottomPadding + 24,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: AbsorbPointer(
          // Yükleme sırasında ekrandaki her türlü dokunmayı engeller
          absorbing: _isLoading,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Yeni Ürün Takibi",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _isLoading ? null : () => context.pop(),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const AddProductLabel(label: "Ürün Linki"),
              AddProductTextField(
                controller: _urlController,
                hint: "https://...",
                icon: Icons.link,
                color: Colors.blue,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 20),

              const AddProductLabel(label: "Hedef Fiyat"),
              AddProductTextField(
                controller: _priceController,
                hint: "Örn: 15.000",
                icon: Icons.notifications_active_outlined,
                color: Colors.orange,
                isPrice: true,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 32),

              // --- DİNAMİK BUTON ---
              AddProductSubmitButton(
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _submit,
              ),

              // --- YÜKLEME DURUM MESAJI ---
              AddProductLoadingMessage(isLoading: _isLoading),
            ],
          ),
        ),
      ),
    );
  }
}
