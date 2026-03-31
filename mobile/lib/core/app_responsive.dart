import 'package:flutter/material.dart';

class AppResponsive {
  AppResponsive._();

  static double screenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  static double screenHeight(BuildContext context) => MediaQuery.of(context).size.height;

  // Breakpoints
  static bool isMobile(BuildContext context) => screenWidth(context) < 600;
  static bool isTablet(BuildContext context) => screenWidth(context) >= 600 && screenWidth(context) < 1200;
  static bool isDesktop(BuildContext context) => screenWidth(context) >= 1200;

  // Relative Scaling
  static double scaleFont(BuildContext context, double baseSize) {
    double width = screenWidth(context);
    if (width > 800) width = 800; // Cap for very wide screens
    return baseSize * (width / 375); // 375 is standard mobile width
  }

  static double scaleSpacing(BuildContext context, double baseSpacing) {
    double width = screenWidth(context);
    if (width > 800) width = 800;
    return baseSpacing * (width / 375);
  }
}
