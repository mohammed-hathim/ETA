import 'package:flutter/material.dart';

class AppConstants {
  // Firebase paths
  static const String sensorCurrentPath = 'sensor/current';
  static const String sensorEnergyPath = 'sensor/energy';
  static const String sensorStatusPath = 'sensor/status';
  static const String sensorTogglePath = 'sensor/deviceOn';

  // Electrical constants
  static const double defaultVoltage = 230.0;
  static const double maxCurrent = 30.0;
  static const double maxPower = 6900.0; // 230 * 30

  // Graph
  static const int maxGraphDataPoints = 60;

  // Animation
  static const Duration animDuration = Duration(milliseconds: 600);
  static const Duration fastAnimDuration = Duration(milliseconds: 300);

  // Notification
  static const String limitChannelId = 'energy_limit_channel';
  static const String limitChannelName = 'Energy Limit Alerts';
}

class AppColors {
  // Primary gradient
  static const Color primaryStart = Color(0xFF6C63FF);
  static const Color primaryEnd = Color(0xFF3B82F6);

  // Dark theme
  static const Color darkBg = Color(0xFF0F0F23);
  static const Color darkSurface = Color(0xFF1A1A3E);
  static const Color darkCard = Color(0xFF232347);
  static const Color darkCardBorder = Color(0xFF2D2D5E);

  // Light theme
  static const Color lightBg = Color(0xFFF0F2F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);

  // Status colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Gauge gradient
  static const List<Color> gaugeGradient = [
    Color(0xFF10B981),
    Color(0xFF3B82F6),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
  ];

  // Chart
  static const Color chartLine = Color(0xFF6C63FF);
  static const Color chartGradientStart = Color(0x406C63FF);
  static const Color chartGradientEnd = Color(0x006C63FF);
}

class AppThemes {
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBg,
    primaryColor: AppColors.primaryStart,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primaryStart,
      secondary: AppColors.primaryEnd,
      surface: AppColors.darkSurface,
      error: AppColors.danger,
    ),
    cardTheme: CardThemeData(
      color: AppColors.darkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.darkCardBorder, width: 1),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.darkSurface,
      selectedItemColor: AppColors.primaryStart,
      unselectedItemColor: Colors.white38,
    ),
  );

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.lightBg,
    primaryColor: AppColors.primaryStart,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primaryStart,
      secondary: AppColors.primaryEnd,
      surface: AppColors.lightSurface,
      error: AppColors.danger,
    ),
    cardTheme: CardThemeData(
      color: AppColors.lightCard,
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: Colors.black87,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.lightSurface,
      selectedItemColor: AppColors.primaryStart,
      unselectedItemColor: Colors.black38,
    ),
  );
}
