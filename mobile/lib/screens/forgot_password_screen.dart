import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/auth_provider.dart';
import '../utils/app_logger.dart';
import '../widgets/common/app_text_field.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/auth_header.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleReset() async {
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showSnack('login.empty_fields_error'.tr(), Colors.orange);
      return;
    }

    // @ ve nokta kontrolü — Türkçe karakterler dahil tüm harflere izin verilir
    if (!email.contains('@') || !email.contains('.')) {
      _showSnack('login.invalid_email'.tr(), Colors.orange);
      return;
    }

    AppLogger.event('forgot_password_attempt', {'email': email});

    final success = await ref.read(authProvider.notifier).forgotPassword(email);

    if (!mounted) return;

    if (success) {
      AppLogger.event('forgot_password_success', {'email': email});
      _showSuccessDialog();
    } else {
      final error = ref.read(authProvider).errorMessage;
      AppLogger.error('forgot_password_failed', error ?? 'unknown');
      _showErrorDialog(error);
    }
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.green),
            const SizedBox(width: 8),
            Text('common.success'.tr()),
          ],
        ),
        content: Text('forgot_password.success_msg'.tr()),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.pop();
            },
            child: const Text('Tamam'),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _showErrorDialog(String? error) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Text('common.error'.tr()),
          ],
        ),
        content: Text(
          error?.isNotEmpty == true
              ? error!
              : 'forgot_password.not_found_msg'.tr(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tamam'),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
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
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : primaryBlue,
          ),
          onPressed: () => context.pop(),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 20.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo + Başlık
                AuthHeader(
                  titleKey: 'forgot_password.title',
                  subtitleKey: 'forgot_password.subtitle',
                  logoHeight: 140,
                ),

                // E-posta — Türkçe karakter desteği için TextInputType.text
                AppTextField(
                  controller: _emailController,
                  labelKey: 'common.email_label',
                  hintKey: 'common.email_hint',
                  keyboardType: TextInputType.text,
                  prefixIcon: Icons.email_outlined,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _handleReset(),
                ),
                const SizedBox(height: 28),

                // Gönder Butonu
                AppButton(
                  label: 'forgot_password.submit_btn'.tr(),
                  isLoading: authState.isLoading,
                  onPressed: _handleReset,
                  leadingIcon: Icons.send_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
