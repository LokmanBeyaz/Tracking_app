import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/auth_provider.dart';
import '../utils/app_logger.dart';
import '../widgets/common/app_text_field.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/auth_header.dart';

import '../utils/toast_helper.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isObscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // 1. Boş alan kontrolü
    if (email.isEmpty || password.isEmpty) {
      _showSnack('login.empty_fields_error'.tr(), Colors.orange);
      return;
    }

    // 2. E-posta format kontrolü — @ içeriyor mu? (Türkçe karakterler dahil tüm harflere izin verilir)
    if (!email.contains('@') || !email.contains('.')) {
      _showSnack('login.invalid_email'.tr(), Colors.orange);
      return;
    }

    AppLogger.event('login_attempt', {'email': email});

    final success = await ref
        .read(authProvider.notifier)
        .login(email, password);

    if (!mounted) return;

    if (success) {
      AppLogger.event('login_success', {'email': email});
      _showSnack('common.success'.tr(), Colors.green);
      context.go('/home');
    } else {
      final error = ref.read(authProvider).errorMessage;
      AppLogger.error('login_failed', error ?? 'unknown');
      _showSnack(error ?? 'common.error'.tr(), Colors.red);
    }
  }

  void _showSnack(String message, Color color) {
    ToastHelper.show(
      context,
      message: message,
      type: color == Colors.green
          ? ToastType.success
          : (color == Colors.orange ? ToastType.warning : ToastType.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark
        ? const Color(0xFF0F1423)
        : const Color(0xFFF8F9FB);
    final primaryBlue = const Color(0xFF2563EB);

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 32.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo + Başlık
                AuthHeader(
                  titleKey: 'login.title',
                  subtitleKey: 'login.subtitle',
                  logoHeight: 140,
                ),

                // E-posta
                AppTextField(
                  controller: _emailController,
                  labelKey: 'common.email_label',
                  hintKey: 'common.email_hint',
                  // NOT: TextInputType.text kullanılıyor — Türkçe karakterlere izin verir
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
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _handleLogin(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isObscure ? Icons.visibility_off : Icons.visibility,
                      color: isDark
                          ? const Color(0xFF6B7280)
                          : const Color(0xFF9CA3AF),
                    ),
                    onPressed: () => setState(() => _isObscure = !_isObscure),
                  ),
                ),

                // Şifremi Unuttum
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push('/forgot-password'),
                    child: Text(
                      'login.forgot_password'.tr(),
                      style: TextStyle(
                        color: primaryBlue,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Giriş Yap Butonu
                AppButton(
                  label: 'login.submit_btn'.tr(),
                  isLoading: authState.isLoading,
                  onPressed: _handleLogin,
                  leadingIcon: Icons.login,
                ),
                const SizedBox(height: 32),

                // Kayıt Ol Linki
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/register'),
                    child: RichText(
                      text: TextSpan(
                        text: 'login.no_account_q'.tr(),
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFF9CA3AF)
                              : const Color(0xFF6B7280),
                          fontSize: 14,
                        ),
                        children: [
                          TextSpan(
                            text: 'login.no_account_link'.tr(),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
