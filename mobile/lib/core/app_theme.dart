import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Tasarımdaki Renkler
  static const Color primaryBlue = Color(0xFF4E6AFF); // Ekran görüntüsündeki mavi
  static const Color accentGreen = Color(0xFF2ECC71); // "Düştü" yazısı yeşili
  
  // Light Mode Renkleri
  static const Color bgLight = Color(0xFFF8F9FB);
  static const Color cardLight = Colors.white;
  static const Color textMainLight = Color(0xFF1A1A1A);
  static const Color textSubLight = Color(0xFF8E8E93);

  // Dark Mode Renkleri (Görseldeki koyu tema)
  static const Color bgDark = Color(0xFF121212); 
  static const Color cardDark = Color(0xFF1E1E1E); // Koyu gri kartlar
  static const Color textMainDark = Colors.white;
  static const Color textSubDark = Color(0xFFB0B0B0);

  // --- AÇIK TEMA ---
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: bgLight,
    primaryColor: primaryBlue,
    cardColor: cardLight,
    textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: textMainLight),
      titleTextStyle: TextStyle(color: textMainLight, fontSize: 24, fontWeight: FontWeight.bold),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
    textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryBlue, // Koyu modda da mavi buton var
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
    ),
  );
}