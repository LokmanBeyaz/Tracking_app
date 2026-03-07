import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/auth_provider.dart';
import '../utils/app_logger.dart';
import '../widgets/common/app_text_field.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/auth_header.dart';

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

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleRegister() async {
    FocusScope.of(context).unfocus();

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // 1. Boş alan kontrolü
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showError('register.empty_fields_error'.tr());
      return;
    }

    // 2. E-posta format kontrolü — Türkçe karakterler dahil tüm harflere izin verilir
    if (!email.contains('@') || !email.contains('.')) {
      _showError('register.invalid_email'.tr());
      return;
    }

    // 3. Şifre uzunluk kontrolü
    if (password.length < 6) {
      _showError('register.password_length_error'.tr());
      return;
    }

    // 4. Şifre eşleşme kontrolü
    if (password != confirmPassword) {
      _showError('register.password_match_error'.tr());
      return;
    }

    AppLogger.event('register_attempt', {'email': email, 'name': name});

    final success = await ref
        .read(authProvider.notifier)
        .register(name, email, password);

    if (success && mounted) {
      AppLogger.event('register_success', {'email': email});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('register.success_msg'.tr()),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go('/login');
    } else {
      final error = ref.read(authProvider).errorMessage;
      AppLogger.error('register_failed', error ?? 'unknown');
      if (mounted) _showError(error ?? 'common.error'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark
        ? const Color(0xFF0F1423)
        : const Color(0xFFF8F9FB);
    final primaryBlue = const Color(0xFF2563EB);
    final hintColor = isDark
        ? const Color(0xFF6B7280)
        : const Color(0xFF9CA3AF);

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
                // Logo + Başlık
                AuthHeader(
                  titleKey: 'register.title',
                  subtitleKey: 'register.subtitle',
                  logoHeight: 120,
                ),

                // İsim
                AppTextField(
                  controller: _nameController,
                  labelKey: 'register.name_label',
                  hintKey: 'register.name_hint',
                  prefixIcon: Icons.person_outline,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),

                // E-posta — TextInputType.text → Türkçe karakterlere izin verir
                AppTextField(
                  controller: _emailController,
                  labelKey: 'common.email_label',
                  hintKey: 'common.email_hint',
                  keyboardType: TextInputType.text,
                  prefixIcon: Icons.email_outlined,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),

                // Şifre
                AppTextField(
                  controller: _passwordController,
                  labelKey: 'common.password_label',
                  hintKey: 'common.password_hint',
                  obscureText: _isObscure,
                  prefixIcon: Icons.lock_outline,
                  textInputAction: TextInputAction.next,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isObscure ? Icons.visibility_off : Icons.visibility,
                      color: hintColor,
                    ),
                    onPressed: () => setState(() => _isObscure = !_isObscure),
                  ),
                ),
                const SizedBox(height: 16),

                // Şifre Tekrar
                AppTextField(
                  controller: _confirmPasswordController,
                  labelKey: 'register.password_retry_label',
                  hintKey: 'common.password_hint',
                  obscureText: _isObscure,
                  prefixIcon: Icons.lock_reset_outlined,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _handleRegister(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isObscure ? Icons.visibility_off : Icons.visibility,
                      color: hintColor,
                    ),
                    onPressed: () => setState(() => _isObscure = !_isObscure),
                  ),
                ),
                const SizedBox(height: 32),

                // Kayıt Ol Butonu
                AppButton(
                  label: 'register.submit_btn'.tr(),
                  isLoading: authState.isLoading,
                  onPressed: _handleRegister,
                  leadingIcon: Icons.person_add_outlined,
                ),
                const SizedBox(height: 28),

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
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
