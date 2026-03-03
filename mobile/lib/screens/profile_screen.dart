import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tracking_app/providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _isPasswordVisible = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPreferences();

    // AuthProvider'dan kullanıcı adını çek (Riverpod)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authProvider).user;
      if (user != null && user.fullName.isNotEmpty) {
        _nameController.text = user.fullName;
      } else {
        _nameController.text = 'profile.default_user_name'.tr();
      }
    });

    // App resume olduğunda izinleri tekrar kontrol etmek için AppLifecycle dinlenebilir
    // Ancak şimdilik sadece loading aşamasında check ediyoruz.
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final status = await Permission.notification.status;
    bool localEnabled = prefs.getBool('notifications_enabled') ?? true;

    // Eğer sistemden bildirim izni kapalıysa switch de kapalı olsun
    if (!status.isGranted && localEnabled) {
      localEnabled = false;
      await prefs.setBool('notifications_enabled', false);
    }

    setState(() {
      _notificationsEnabled = localEnabled;
    });
  }

  Future<void> _savePreferences(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    setState(() {
      _notificationsEnabled = value;
    });
  }

  Future<void> _toggleNotification(bool value) async {
    if (value) {
      // Açmaya çalışıyorsa sistemden izni kontrol et
      final status = await Permission.notification.status;
      if (status.isGranted) {
        _savePreferences(true);
      } else {
        // İzin isteği dialogu
        final wantToAllow = await _showPermissionDialog();
        if (wantToAllow == true) {
          final requestStatus = await Permission.notification.request();
          if (requestStatus.isGranted) {
            _savePreferences(true);
          } else if (requestStatus.isPermanentlyDenied) {
            _showSettingsDialog();
          } else {
            setState(() {
              _notificationsEnabled = false;
            });
          }
        } else {
          setState(() {
            _notificationsEnabled = false;
          });
        }
      }
    } else {
      // Kapatıyorsa lokal olarak kapalı işaretle
      _savePreferences(false);
    }
  }

  Future<bool?> _showPermissionDialog() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          title: Text(
            'profile.permission_title'.tr(),
            style: TextStyle(color: isDark ? Colors.white : Colors.black),
          ),
          content: Text(
            'profile.permission_desc'.tr(),
            style: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                'profile.permission_deny'.tr(),
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D7BFE),
              ),
              child: Text(
                'profile.permission_accept'.tr(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showSettingsDialog() {
    return showDialog<void>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          title: Text(
            'profile.permission_title'.tr(),
            style: TextStyle(color: isDark ? Colors.white : Colors.black),
          ),
          content: Text(
            'profile.permission_settings_desc'.tr(),
            style: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'common.cancel'.tr(),
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                openAppSettings();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D7BFE),
              ),
              child: Text(
                'profile.permission_settings_btn'.tr(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Renk Tanımlamaları
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF222222);
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final inputBgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final inputBorderColor = isDark
        ? const Color(0xFF333333)
        : const Color(0xFFE5E7EB);
    final blueColor = const Color(0xFF2D7BFE);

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
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık: Hesap Bilgileri
            Text(
              'profile.account_info'.tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'profile.account_desc'.tr(),
              style: TextStyle(fontSize: 13, color: subtitleColor),
            ),
            const SizedBox(height: 32),

            // Giriş Alanı: Ad Soyad
            Text(
              'profile.name_label'.tr(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: inputBgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: inputBorderColor),
              ),
              child: TextField(
                controller: _nameController,
                style: TextStyle(color: textColor, fontSize: 15),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'profile.name_hint'.tr(),
                  hintStyle: TextStyle(color: subtitleColor),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Giriş Alanı: Yeni Şifre
            Text(
              'profile.password_label'.tr(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: inputBgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: inputBorderColor),
              ),
              child: TextField(
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  letterSpacing: _isPasswordVisible ? 0 : 3,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'profile.password_hint'.tr(),
                  hintStyle: TextStyle(color: subtitleColor, letterSpacing: 0),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: subtitleColor,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Şifre limiti uyarısı
            Text(
              'profile.password_note'.tr(),
              style: TextStyle(
                fontSize: 11,
                color: Colors.orange.withOpacity(0.9),
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 32),

            // Bildirimler Anahtarı
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'profile.notifications_label'.tr(),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'profile.notifications_desc'.tr(),
                      style: TextStyle(fontSize: 12, color: subtitleColor),
                    ),
                  ],
                ),
                Switch(
                  value: _notificationsEnabled,
                  activeColor: Colors.white,
                  activeTrackColor: blueColor,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: isDark
                      ? const Color(0xFF333333)
                      : const Color(0xFFE5E7EB),
                  onChanged: (val) {
                    _toggleNotification(val);
                  },
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Güncelle Butonu
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  final authNotifier = ref.read(authProvider.notifier);
                  final authState = ref.read(authProvider);

                  // if loading, prevent double press
                  if (authState.isLoading) return;

                  final fullName = _nameController.text.trim();
                  final newPassword = _passwordController.text.trim();

                  final success = await authNotifier.updateProfile(
                    fullName.isNotEmpty ? fullName : null,
                    newPassword.isNotEmpty ? newPassword : null,
                  );

                  if (success) {
                    if (!context.mounted) return;
                    String pwdInfo = newPassword.isNotEmpty
                        ? ' (Şifre yenilendi)'
                        : '';
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${'profile.success_msg'.tr()}$pwdInfo'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    _passwordController.clear(); // Şifre kutusunu temizle
                  } else {
                    if (!context.mounted) return;
                    final currentError =
                        ref.read(authProvider).errorMessage ??
                        'profile.error_msg'.tr();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(currentError),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: blueColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'profile.update_btn'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
