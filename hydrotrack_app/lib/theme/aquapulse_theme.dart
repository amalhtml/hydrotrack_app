import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AquaPulseColors {
  static const ocean = Color(0xFF167F89);
  static const oceanDeep = Color(0xFF00363B);
  static const oceanDark = Color(0xFF004F56);
  static const oceanLight = Color(0xFF5FB8C3);
  static const seafoam = Color(0xFFA5E9E5);
  static const seafoamPale = Color(0xFFCBF9FF);
  static const mist = Color(0xFFF2FFFD);
  static const cream = Color(0xFFFFF0C2);
  static const creamWarm = Color(0xFFF1E2B5);
}

class AquaPulseTheme {
  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AquaPulseColors.mist,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AquaPulseColors.ocean,
        primary: AquaPulseColors.ocean,
        onPrimary: Colors.white,
        secondary: AquaPulseColors.seafoam,
        surface: AquaPulseColors.mist,
        onSurface: AquaPulseColors.oceanDeep,
      ),
    );
    return base.copyWith(
      textTheme: GoogleFonts.spinnakerTextTheme(base.textTheme).copyWith(
        headlineMedium: GoogleFonts.fredoka(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AquaPulseColors.oceanDeep,
        ),
        titleMedium: GoogleFonts.fredoka(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AquaPulseColors.oceanDeep,
        ),
        titleLarge: GoogleFonts.fredoka(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          color: AquaPulseColors.oceanDeep,
        ),
      ),
    );
  }
}
