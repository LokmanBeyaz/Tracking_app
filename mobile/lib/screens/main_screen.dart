import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:tracking_app/screens/analysis_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart'; // YENİ EKLENEN PROFİL SAYFASI

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  // Sayfalar
  final List<Widget> _pages = [
    const HomeScreen(),
    const AnalysisScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Seçili sayfayı göster
      body: _pages[_currentIndex],

      // ALT MENÜ TASARIMI (ÖZEL)
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.05),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 32.0,
              vertical: 6.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(0, 'common.nav_home'.tr(), Icons.home_filled),
                _buildNavItem(1, 'common.nav_analysis'.tr(), Icons.bar_chart),
                _buildNavItem(2, 'common.nav_profile'.tr(), Icons.person),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, String label, IconData icon) {
    final isSelected = _currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Aktif Renk (Mavi)
    final activeColor = const Color(0xFF2D7BFE);
    // İnaktif Renk (Gri)
    final inactiveColor = isDark ? Colors.grey[500] : Colors.grey[400];

    final color = isSelected ? activeColor : inactiveColor!;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 80, // Tıklama genişliği
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                letterSpacing: 0.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            // DOT (Nokta) indicator
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: isSelected ? activeColor : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
