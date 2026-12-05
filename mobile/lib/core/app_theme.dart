import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Tasarımdaki Renkler
  static const Color primaryBlue = Color(0xFF4E6AFF);
  static const Color secondaryGreen = Color(0xFF2ECC71); // accentGreen yerine daha açıklayıcı
  static const Color accentGreen = Color(0xFF2ECC71);
  static const Color errorRed = Color(0xFFE74C3C);
  static const Color warningOrange = Color(0xFFF39C12);
  
  // Light Mode Renkleri
  static const Color bgLight = Color(0xFFF8F9FB);
  static const Color cardLight = Colors.white;
  static const Color textMainLight = Color(0xFF1A1A1A);
  static const Color textSubLight = Color(0xFF8E8E93);

  // Dark Mode Renkleri
  static const Color bgDark = Color(0xFF121212); 
  static const Color cardDark = Color(0xFF1E1E1E);
  static const Color textMainDark = Colors.white;
  static const Color textSubDark = Color(0xFFB0B0B0);

  // Tasarım Öğeleri
  static const double radiusXS = 8.0;
  static const double radiusS = 12.0;
  static const double radiusM = 16.0;
  static const double radiusL = 28.0;
  
  static const double paddingXS = 8.0;
  static const double paddingS = 12.0;
  static const double paddingM = 20.0;
  static const double paddingL = 32.0;
  static const double paddingXL = 48.0;

  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 15,
      offset: const Offset(0, 5),
    ),
  ];

  // --- AÇIK TEMA ---
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: bgLight,
    primaryColor: primaryBlue,
    cardColor: cardLight,
    dividerColor: Colors.grey[200],
    textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: textMainLight),
      titleTextStyle: TextStyle(color: textMainLight, fontSize: 18, fontWeight: FontWeight.bold),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusM)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
  );

  // --- KOYU TEMA ---
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bgDark,
    primaryColor: primaryBlue,
    cardColor: cardDark,
    dividerColor: Colors.white.withValues(alpha: 0.1),
    textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusM)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
  );
}