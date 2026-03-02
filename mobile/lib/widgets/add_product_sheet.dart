import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/product_provider.dart';

// --- FİYAT FORMATLAYICI (1.000, 10.000 vb.) ---
class PriceInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) return const TextEditingValue(text: '');
    final formatter = NumberFormat('#,###', 'tr_TR');
    String formatted = formatter.format(int.parse(digitsOnly));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class AddProductSheet extends ConsumerStatefulWidget {
  const AddProductSheet({super.key});

  @override
  ConsumerState<AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends ConsumerState<AddProductSheet> {
  final _urlController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isLoading = false;

  // Yükleme sırasında dönüşümlü gösterilecek mesajlar
  static const _loadingMessages = [
    "🌐 Ürün sayfası açılıyor...",
    "🔍 Fiyat bilgisi taranıyor...",
    "🖼️  Ürün görselleri alınıyor...",
    "📦 Veriler kaydediliyor...",
    "⏳ Bu işlem 30-60 saniye sürebilir...",
    "🔒 Bot koruması aşılıyor...",
    "✅ Neredeyse bitti...",
  ];
  int _loadingMsgIndex = 0;
  Timer? _msgTimer;

  @override
  void dispose() {
    _msgTimer?.cancel();
    _urlController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _startLoadingMessages() {
    _loadingMsgIndex = 0;
    _msgTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) {
        setState(() {
          _loadingMsgIndex = (_loadingMsgIndex + 1) % _loadingMessages.length;
        });
      }
    });
  }

  void _stopLoadingMessages() {
    _msgTimer?.cancel();
    _msgTimer = null;
  }

  // --- ŞIK UYARI DİYALOĞU ---
  void _showErrorDialog(
    String title,
    String message,
    IconData icon,
    Color color,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Text(message, style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Tamam",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF4E6AFF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submit() async {
    FocusScope.of(context).unfocus();

    final url = _urlController.text.trim();
    final cleanPriceStr = _priceController.text.replaceAll('.', '');

    if (url.isEmpty || cleanPriceStr.isEmpty) {
      _showErrorDialog(
        "Eksik Bilgi",
        "Lütfen tüm alanları doldurun.",
        Icons.warning_amber_rounded,
        Colors.orange,
      );
      return;
    }

    if (!url.startsWith('http')) {
      _showErrorDialog(
        "Geçersiz Link",
        "Lütfen geçerli bir ürün linki yapıştırın.",
        Icons.link_off,
        Colors.red,
      );
      return;
    }

    final targetPrice = double.tryParse(cleanPriceStr);

    // Yükleme durumunu başlat
    setState(() => _isLoading = true);
    _startLoadingMessages();

    // Backend isteği (Bu süreç artık 15-20 saniye sürecek şekilde ayarlandı)
    final errorMessage = await ref
        .read(productProvider.notifier)
        .addProduct(url, targetPrice!);

    if (mounted) {
      _stopLoadingMessages();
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
        _showErrorDialog(
          "İşlem Başarısız",
          errorMessage,
          errorMessage.contains("zaten")
              ? Icons.info_outline
              : Icons.error_outline,
          errorMessage.contains("zaten") ? Colors.blue : Colors.red,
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

              _buildInputLabel("Ürün Linki"),
              _buildTextField(
                controller: _urlController,
                hint: "https://...",
                icon: Icons.link,
                color: Colors.blue,
              ),
              const SizedBox(height: 20),

              _buildInputLabel("Hedef Fiyat"),
              _buildTextField(
                controller: _priceController,
                hint: "Örn: 15.000",
                icon: Icons.notifications_active_outlined,
                color: Colors.orange,
                isPrice: true,
              ),
              const SizedBox(height: 32),

              // --- DİNAMİK BUTON ---
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4E6AFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Text(
                              "Ürün Analiz Ediliyor...",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          'Takibi Başlat',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              // --- YÜKLEME DURUM MESAJI ---
              if (_isLoading) ...[
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Text(
                    _loadingMessages[_loadingMsgIndex],
                    key: ValueKey(_loadingMsgIndex),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    "Lütfen uygulamayı kapatmayın",
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color color,
    bool isPrice = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: controller,
        enabled: !_isLoading,
        keyboardType: isPrice ? TextInputType.number : TextInputType.url,
        inputFormatters: isPrice
            ? [FilteringTextInputFormatter.digitsOnly, PriceInputFormatter()]
            : [],
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: color),
          suffixText: isPrice ? "TL  " : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}
