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
      _nameController.text = user?.fullName ?? 'profile.default_user_name'.tr();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.textMainDark : AppTheme.textMainLight;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.bgDark : AppTheme.bgLight,
      appBar: _buildAppBar(context, textColor),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: AppTheme.paddingM, vertical: AppTheme.paddingS),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - AppTheme.paddingS * 2),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, textColor, isDark),
                  SizedBox(height: AppTheme.paddingL),
                  ProfileInputField(
                    label: 'profile.name_label'.tr(),
                    controller: _nameController,
                    hintText: 'profile.name_hint'.tr(),
                  ),
                  SizedBox(height: AppTheme.paddingM),
                  _buildPasswordField(isDark),
                  const Spacer(),
                  const SizedBox(height: AppTheme.paddingXL),
                  _buildUpdateButton(context, authState),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, Color textColor) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Text('profile.title'.tr(), style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: AppResponsive.scaleFont(context, 18))),
      centerTitle: true,
      actions: [
        IconButton(onPressed: _handleLogout, icon: const Icon(Icons.logout, color: AppTheme.errorRed), tooltip: 'profile.logout_btn'.tr()),
        SizedBox(width: AppTheme.paddingXS),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, Color textColor, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('profile.account_info'.tr(), style: TextStyle(fontSize: AppResponsive.scaleFont(context, 18), fontWeight: FontWeight.w700, color: textColor)),
        SizedBox(height: AppTheme.paddingXS),
        Text('profile.account_desc'.tr(), style: TextStyle(fontSize: AppResponsive.scaleFont(context, 13), color: isDark ? AppTheme.textSubDark : AppTheme.textSubLight)),
      ],
    );
  }

  Widget _buildPasswordField(bool isDark) {
    return ProfileInputField(
      label: 'profile.password_label'.tr(),
      controller: _passwordController,
      hintText: 'profile.password_hint'.tr(),
      obscureText: !_isPasswordVisible,
      letterSpacing: _isPasswordVisible ? 0 : 3,
      noteText: 'profile.password_note'.tr(),
      suffixIcon: IconButton(
        icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: isDark ? AppTheme.textSubDark : AppTheme.textSubLight, size: 20),
        onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
      ),
    );
  }

  Widget _buildUpdateButton(BuildContext context, AuthState authState) {
    return SizedBox(
      width: double.infinity,
      height: AppResponsive.scaleFont(context, 54),
      child: ElevatedButton(
        onPressed: authState.isLoading ? null : _handleUpdate,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusS)),
          elevation: 0,
        ),
        child: Text('profile.update_btn'.tr(), style: TextStyle(fontSize: AppResponsive.scaleFont(context, 16), fontWeight: FontWeight.w600)),
      ),
    );
  }

  Future<void> _handleUpdate() async {
    final success = await ref
        .read(authProvider.notifier)
        .updateProfile(_nameController.text.trim(), _passwordController.text.trim());
    if (!mounted) return;
    if (success) {
      ToastHelper.success(context, 'profile.success_msg'.tr());
      _passwordController.clear();
    } else {
      ToastHelper.error(
        context,
        ref.read(authProvider).errorMessage ?? 'profile.error_msg'.tr(),
      );
    }
  }

  void _handleLogout() {
    AppDialogs.showConfirmDialog(
      context: context,
      title: 'profile.logout_title'.tr(),
      content: 'profile.logout_desc'.tr(),
      confirmText: 'profile.logout_btn'.tr(),
      icon: Icons.logout_rounded,
      confirmColor: AppTheme.errorRed,
      onConfirm: () => ref.read(authProvider.notifier).logout(),
    );
  }
}
