import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tracking_app/providers/auth_provider.dart';
import '../widgets/profile/profile_input_field.dart';
import '../utils/app_dialogs.dart';
import '../utils/toast_helper.dart';
import '../core/app_theme.dart';
import '../core/app_responsive.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isPasswordVisible = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authProvider).user;
      if (user != null && user.fullName.isNotEmpty) {
        _nameController.text = user.fullName;
      } else {
        _nameController.text = 'profile.default_user_name'.tr();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogout() {
    AppDialogs.showConfirmDialog(
      context: context,
      title: 'profile.logout_title'.tr(),
      content: 'profile.logout_desc'.tr(),
      confirmText: 'profile.logout_btn'.tr(),
      icon: Icons.logout_rounded,
      confirmColor: AppTheme.errorRed,
      onConfirm: () async {
        await ref.read(authProvider.notifier).logout();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.bgDark : AppTheme.bgLight;
    final textColor = isDark ? AppTheme.textMainDark : AppTheme.textMainLight;
    final subtitleColor = isDark ? AppTheme.textSubDark : AppTheme.textSubLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          'profile.title'.tr(),
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: AppResponsive.scaleFont(context, 18),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout, color: AppTheme.errorRed),
            tooltip: 'profile.logout_btn'.tr(),
          ),
          SizedBox(width: AppTheme.paddingXS),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppTheme.paddingM,
              vertical: AppTheme.paddingS,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - AppTheme.paddingS * 2),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hesap Bilgileri
                    Text(
                      'profile.account_info'.tr(),
                      style: TextStyle(
                        fontSize: AppResponsive.scaleFont(context, 18),
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: AppTheme.paddingXS),
                    Text(
                      'profile.account_desc'.tr(),
                      style: TextStyle(
                        fontSize: AppResponsive.scaleFont(context, 13),
                        color: subtitleColor,
                      ),
                    ),
                    SizedBox(height: AppTheme.paddingL),

                    // Giriş Alanı: Ad Soyad
                    ProfileInputField(
                      label: 'profile.name_label'.tr(),
                      controller: _nameController,
                      hintText: 'profile.name_hint'.tr(),
                    ),
                    SizedBox(height: AppTheme.paddingM),

                    // Giriş Alanı: Yeni Şifre
                    ProfileInputField(
                      label: 'profile.password_label'.tr(),
                      controller: _passwordController,
                      hintText: 'profile.password_hint'.tr(),
                      obscureText: !_isPasswordVisible,
                      letterSpacing: _isPasswordVisible ? 0 : 3,
                      noteText: 'profile.password_note'.tr(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: subtitleColor,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() => _isPasswordVisible = !_isPasswordVisible);
                        },
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: AppTheme.paddingXL),

              // Güncelle Butonu
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: double.infinity,
                  minHeight: AppResponsive.scaleFont(context, 54),
                ),
                child: ElevatedButton(
                  onPressed: () async {
                    final authNotifier = ref.read(authProvider.notifier);
                    final authState = ref.read(authProvider);

                    if (authState.isLoading) return;

                    final fullName = _nameController.text.trim();
                    final newPassword = _passwordController.text.trim();

                    final success = await authNotifier.updateProfile(
                      fullName.isNotEmpty ? fullName : null,
                      newPassword.isNotEmpty ? newPassword : null,
                    );

                    if (!context.mounted) return;
                    if (success) {
                      String pwdInfo = newPassword.isNotEmpty
                          ? 'profile.password_updated_info'.tr()
                          : '';
                      ToastHelper.success(
                        context,
                        '${'profile.success_msg'.tr()}$pwdInfo',
                      );
                      _passwordController.clear();
                    } else {
                      final currentError =
                          ref.read(authProvider).errorMessage ??
                          'profile.error_msg'.tr();
                      ToastHelper.error(context, currentError);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    ),
                    elevation: 0,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'profile.update_btn'.tr(),
                      style: TextStyle(
                        fontSize: AppResponsive.scaleFont(context, 16),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
