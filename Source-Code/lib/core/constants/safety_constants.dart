import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand palette: Modern Blue, Emergency Red, White, Light Grey
  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color primaryBlueDark = Color(0xFF0D47A1);
  static const Color accentBlue = Color(0xFF1E88E5);
  static const Color softBlue = Color(0xFFE3F2FD);

  static const Color emergencyRed = Color(0xFFD32F2F);
  static const Color emergencyRedDark = Color(0xFFB71C1C);
  static const Color softRed = Color(0xFFFFEBEE);

  static const Color safeGreen = Color(0xFF2E7D32);
  static const Color softGreen = Color(0xFFE8F5E9);

  static const Color warningAmber = Color(0xFFEF6C00);
  static const Color softAmber = Color(0xFFFFF3E0);

  static const Color purpleStairs = Color(0xFF6A1B9A);
  static const Color tealAccessible = Color(0xFF00695C);

  static const Color lightGrey = Color(0xFFF3F5F7);
  static const Color borderGrey = Color(0xFFDCE2E8);
  static const Color mutedText = Color(0xFF5F6B7A);

  static const Color darkBg = Color(0xFF0F1722);
  static const Color darkSurface = Color(0xFF182230);
  static const Color darkCard = Color(0xFF1F2B3C);
  static const Color darkBorder = Color(0xFF2D3C50);
}

class SafetyConstants {
  SafetyConstants._();

  static const String appName = 'EvacuationFlow';
  static const String tagline = 'Plan Safe. Evacuate Smart.';
  static const String version = '1.0.0';

  static const List<String> buildingTypes = [
    'Apartment',
    'School',
    'College',
    'Hospital',
    'Office',
    'Commercial',
    'Warehouse',
    'Other',
  ];

  static const double defaultFloorWidth = 1000.0;
  static const double defaultFloorHeight = 680.0;
  static const int routeGridCols = 40;
  static const int routeGridRows = 28;
}
