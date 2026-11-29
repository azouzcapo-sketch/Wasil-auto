import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const accent = Color(0xFFE8452C);
  static const ink = Color(0xFF1B1B1F);
  static const ink2 = Color(0xFF2A2A30);
  static const ground = Color(0xFFF7F5F2);
  static const line = Color(0xFFE2DDD6);
  static const muted = Color(0xFF5E5E66);
  static const mutedOnDark = Color(0xFFB4B4BC);
  static const green = Color(0xFF0F8A6A);
  static const greenSoft = Color(0xFFDDF1E8);
  static const greenText = Color(0xFF0B5E47);
  static const amberSoft = Color(0xFFFFF0C9);
  static const amberText = Color(0xFF6B4A00);
  static const redSoft = Color(0xFFFCE3D9);
  static const redText = Color(0xFF9A2A14);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      primary: AppColors.accent,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.ground,
  );
  final body = GoogleFonts.interTextTheme(base.textTheme);
  return base.copyWith(
    textTheme: body.copyWith(
      headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.ink),
      titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink),
      titleMedium: GoogleFonts.spaceGrotesk(
          fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 48),
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

String formatDt(double v) =>
    '${v.toStringAsFixed(3).replaceAll('.', ',')} DT';
