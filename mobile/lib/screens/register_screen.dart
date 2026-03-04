import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isObscure = true;
  // --- HATA GÖSTERME YARDIMCISI ---
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating, // Daha şık görünüm
      ),
    );
  }

  void _handleRegister() async {
    FocusScope.of(context).unfocus(); // Klavyeyi kapat

    // Verileri al ve boşlukları temizle
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // 1. BOŞ ALAN KONTROLÜ
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showError('register.empty_fields_error'.tr());
      return;
    }

    // 2. GMAIL UZANTISI KONTROLÜ
    if (!email.contains('@')) {
      _showError('register.invalid_email'.tr());
      return;
    }

    // 3. ŞİFRE UZUNLUK KONTROLÜ (Opsiyonel ama önerilir)
    if (password.length < 6) {
      _showError('Şifre en az 6 karakter olmalıdır.');
      return;
    }

    // 4. ŞİFRE EŞLEŞME KONTROLÜ
    if (password != confirmPassword) {
      _showError('register.password_match_error'.tr());
      return;
    }

    // --- HER ŞEY TAMAMSA KAYIT İSTEĞİ AT ---
    final success = await ref
        .read(authProvider.notifier)
        .register(name, email, password);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('register.success_msg'.tr()),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go('/login'); // Giriş ekranına yönlendir
    } else {
      final error = ref.read(authProvider).errorMessage;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error ?? 'common.error'.tr()),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Figma renkleri
    final scaffoldBg = isDark
        ? const Color(0xFF0F1423)
        : const Color(0xFFF8F9FB);
    final inputBg = isDark ? const Color(0xFF1F2937) : const Color(0xFFF9FAFB);
    final inputBorderColor = isDark
        ? Colors.transparent
        : const Color(0xFFE5E7EB);
    final inputTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final labelColor = isDark ? Colors.white : const Color(0xFF111827);
    final hintColor = isDark
        ? const Color(0xFF6B7280)
        : const Color(0xFF9CA3AF);
    final primaryBlue = const Color(0xFF2563EB);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : primaryBlue,
          ),
          onPressed: () => context.go('/login'),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 10.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                Center(
                  child: Image.asset(
                    isDark
                        ? 'assets/images/logo_white.png'
                        : 'assets/images/logo_blue.png',
                    height:
                        130, // Ekrana sığması içi loginscreen'den 20px daha ufak
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 24),

                // Başlıklar
                Center(
                  child: Text(
                    'register.title'.tr(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF111827),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'register.subtitle'.tr(),
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark
                          ? const Color(0xFF9CA3AF)
                          : const Color(0xFF6B7280),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // İsim Input
                _buildLabel('register.name_label'.tr(), labelColor),
                TextField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  style: TextStyle(color: inputTextColor, fontSize: 15),
                  decoration: _inputDecoration(
                    hint: 'register.name_hint'.tr(),
                    icon: Icons.person,
                    isDark: isDark,
                    inputBg: inputBg,
                    inputBorderColor: inputBorderColor,
                    hintColor: hintColor,
                    primaryBlue: primaryBlue,
                  ),
                ),
                const SizedBox(height: 16),

                // Email Input
                _buildLabel('common.email_label'.tr(), labelColor),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  style: TextStyle(color: inputTextColor, fontSize: 15),
                  decoration: _inputDecoration(
                    hint: 'common.email_hint'.tr(),
                    icon: Icons.email,
                    isDark: isDark,
                    inputBg: inputBg,
                    inputBorderColor: inputBorderColor,
                    hintColor: hintColor,
                    primaryBlue: primaryBlue,
                  ),
                ),
                const SizedBox(height: 16),

                // Şifre Input
                _buildLabel('common.password_label'.tr(), labelColor),
                TextField(
                  controller: _passwordController,
                  obscureText: _isObscure,
                  textInputAction: TextInputAction.next,
                  style: TextStyle(color: inputTextColor, fontSize: 15),
                  decoration:
                      _inputDecoration(
                        hint: 'common.password_hint'.tr(),
                        icon: Icons.lock,
                        isDark: isDark,
                        inputBg: inputBg,
                        inputBorderColor: inputBorderColor,
                        hintColor: hintColor,
                        primaryBlue: primaryBlue,
                      ).copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isObscure
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: hintColor,
                          ),
                          onPressed: () =>
                              setState(() => _isObscure = !_isObscure),
                        ),
                      ),
                ),
                const SizedBox(height: 16),

                // Şifre Tekrar Input
                _buildLabel('register.password_retry_label'.tr(), labelColor),
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: _isObscure,
                  textInputAction: TextInputAction.done,
                  style: TextStyle(color: inputTextColor, fontSize: 15),
                  onSubmitted: (_) => _handleRegister(),
                  decoration:
                      _inputDecoration(
                        hint: 'common.password_hint'.tr(),
                        icon: Icons
                            .history, // Görseldeki reset/history ikonu gibi
                        isDark: isDark,
                        inputBg: inputBg,
                        inputBorderColor: inputBorderColor,
                        hintColor: hintColor,
                        primaryBlue: primaryBlue,
                      ).copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isObscure
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: hintColor,
                          ),
                          onPressed: () =>
                              setState(() => _isObscure = !_isObscure),
                        ),
                      ),
                ),
                const SizedBox(height: 32),

                // Kayıt Butonu
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: authState.isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: authState.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : Text(
                            'register.submit_btn'.tr(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 32),

                // Giriş Linki
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/login'),
                    child: RichText(
                      text: TextSpan(
                        text: 'register.has_account_q'.tr(),
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFF9CA3AF)
                              : const Color(0xFF6B7280),
                          fontSize: 14,
                        ),
                        children: [
                          TextSpan(
                            text: 'register.has_account_link'.tr(),
                            style: TextStyle(
                              color: primaryBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- ORTAK TASARIM YARDIMCILARI ---
  Widget _buildLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: color,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    required bool isDark,
    required Color inputBg,
    required Color inputBorderColor,
    required Color hintColor,
    required Color primaryBlue,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: hintColor, fontSize: 14),
      filled: true,
      fillColor: inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: isDark
            ? BorderSide.none
            : BorderSide(color: inputBorderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: isDark
            ? BorderSide.none
            : BorderSide(color: inputBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primaryBlue, width: 2),
      ),
      prefixIcon: Icon(icon, color: hintColor, size: 20),
    );
  }
}
