import 'package:flutter/material.dart';

/// Visual identity for Thunder Rage: a dark, divine, electric-blue palette
/// with golden Greek accents.
class AppColors {
  AppColors._();

  static const Color deepNight = Color(0xFF070B22);
  static const Color night = Color(0xFF0A0E2A);
  static const Color panel = Color(0xFF141A3D);
  static const Color panelLight = Color(0xFF1F2A55);
  static const Color gold = Color(0xFFF4C95D);
  static const Color goldDark = Color(0xFFB8860B);
  static const Color thunder = Color(0xFF49C7FF);
  static const Color thunderDeep = Color(0xFF2A7BE4);
  static const Color health = Color(0xFFFF5470);
  static const Color emerald = Color(0xFF3FCF6A);
  static const Color magic = Color(0xFFB66BFF);
  static const Color textDim = Color(0xFFB7BEE0);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.night,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.gold,
        secondary: AppColors.thunder,
        surface: AppColors.panel,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
        fontFamily: 'serif',
      ),
    );
  }

  /// A reusable gradient for the divine sky background.
  static const LinearGradient skyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.deepNight, AppColors.night, Color(0xFF101840)],
  );
}
