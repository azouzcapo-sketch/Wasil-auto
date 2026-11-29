import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class C {
  static const navy = Color(0xFF0E2A47);
  static const navy2 = Color(0xFF173A5E);
  static const amber = Color(0xFFFFB020);
  static const amberDark = Color(0xFF8A5A00);
  static const ground = Color(0xFFF4F6F8);
  static const card = Colors.white;
  static const line = Color(0xFFDDE3EA);
  static const text = Color(0xFF14202E);
  static const muted = Color(0xFF55606E);
  static const onNavyMuted = Color(0xFFB9C6D6);
  static const green = Color(0xFF0F7A55);
  static const greenSoft = Color(0xFFDDF3EA);
  static const red = Color(0xFFB3261E);
  static const redSoft = Color(0xFFFBE2DF);
  static const blueSoft = Color(0xFFE2ECF8);
  static const amberSoft = Color(0xFFFFF1D2);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.navy,
      primary: C.navy,
      secondary: C.amber,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: C.ground,
  );
  final text = GoogleFonts.cairoTextTheme(base.textTheme).apply(
    bodyColor: C.text,
    displayColor: C.text,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  return base.copyWith(
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: C.navy,
      foregroundColor: Colors.white,
      titleTextStyle: GoogleFonts.cairo(
          fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: shape,
        textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: shape,
        foregroundColor: C.navy,
        side: const BorderSide(color: C.line),
        textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: C.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: C.line),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: C.amberSoft,
      labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600)),
    ),
  );
}

/// 85 → « 85,000 د.ت »
String money(double v) => '${v.toStringAsFixed(3).replaceAll('.', ',')} د.ت';
