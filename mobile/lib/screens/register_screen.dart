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
  void _showError(String messageKey) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(messageKey.tr()), 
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
    if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showError('register.empty_fields_error');
      return;
    }

    // 2. GMAIL UZANTISI KONTROLÜ
    if (!email.endsWith('@gmail.com')) {
      _showError('register.invalid_email');
      return;
    }

    // 3. ŞİFRE UZUNLUK KONTROLÜ (Opsiyonel ama önerilir)
    if (password.length < 6) {
      _showError('register.password_length_error');
      return;
    }

    // 4. ŞİFRE EŞLEŞME KONTROLÜ
    if (password != confirmPassword) {
      _showError('register.password_match_error');
      return;
    }

    // --- HER ŞEY TAMAMSA KAYIT İSTEĞİ AT ---
    final success = await ref.read(authProvider.notifier).register(
      name,
      email,
      password,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('register.success_msg'.tr()),
          backgroundColor: Colors.green,
        ),
      );
      context.go('/login'); // Giriş ekranına yönlendir
    } else {
      final error = ref.read(authProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'common.error'.tr()), 
          backgroundColor: Colors.red
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // İkon
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.person_add_alt_1, 
                      size: 40, 
                      color: Theme.of(context).primaryColor
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Başlıklar
                Text(
                  'register.title'.tr(),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'register.subtitle'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 32),
            
                // İsim Input
                _buildLabel('register.name_label'.tr()),
                TextField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next, // Klavyede "İleri" tuşu
                  decoration: InputDecoration(
                    hintText: 'register.name_hint'.tr(),
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),
            
                // Email Input
                _buildLabel('common.email_label'.tr()),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: 'common.email_hint'.tr(), // eposta@gmail.com ipucu verebilirsin
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
            
                // Şifre Input
                _buildLabel('common.password_label'.tr()),
                TextField(
                  controller: _passwordController,
                  obscureText: _isObscure,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: 'common.password_hint'.tr(),
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _isObscure = !_isObscure),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
            
                // Şifre Tekrar Input
                _buildLabel('register.password_retry_label'.tr()),
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: _isObscure,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _handleRegister(), // Klavyeden "Tamam" diyince kayıt ol
                  decoration: InputDecoration(
                    hintText: 'common.password_hint'.tr(),
                    prefixIcon: const Icon(Icons.lock_reset),
                  ),
                ),
                const SizedBox(height: 32),
            
                // Kayıt Butonu
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: authState.isLoading ? null : _handleRegister,
                    child: authState.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text('register.submit_btn'.tr()),
                  ),
                ),
            
                const SizedBox(height: 24),
            
                // Giriş Linki
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text(
                      'register.has_account'.tr(),
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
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

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}