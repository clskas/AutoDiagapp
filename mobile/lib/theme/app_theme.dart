import 'package:flutter/material.dart';

class AppColors {
  static const vertD = Color(0xFF074A1C);
  static const vert = Color(0xFF0A6E2A);
  static const vertL = Color(0xFFEAF3DE);
  static const orange = Color(0xFFE87A1A);
  static const rouge = Color(0xFFCC1C1C);
  static const bleu = Color(0xFF155FA5);
  static const gris = Color(0xFF4A4A4A);
  static const gcl = Color(0xFFF4F4F4);
  static const blanc = Color(0xFFFFFFFF);
  static const noir = Color(0xFF0D0D0D);
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: false,
    fontFamily: 'sans-serif',
    scaffoldBackgroundColor: const Color(0xFFF8F8F8),
    colorScheme: const ColorScheme.light(
      primary: AppColors.vert,
      secondary: AppColors.orange,
      error: AppColors.rouge,
      surface: AppColors.blanc,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.vert,
      foregroundColor: AppColors.blanc,
      elevation: 0,
    ),
  );
}
