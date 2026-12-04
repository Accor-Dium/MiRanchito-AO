import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const crema = Color(0xFFF5EACB);
  static const fondo = Color(0xFFFBF7F0);
  static const terracota = Color(0xFFA8432F);
  static const tinta = Color(0xFF2B211C);
  static const gris = Color(0xFF6F625A);
  static const borde = Color(0xFFE4D8BC);
  static const chipOn = Color(0xFFF3DDA6);
  static const verdeFondo = Color(0xFFDCEBDD);
  static const verde = Color(0xFF1F4D2B);
  static const tag = Color(0xFFF4D9D2);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.terracota, surface: AppColors.fondo),
    scaffoldBackgroundColor: AppColors.fondo,
  );
  final emoji = GoogleFonts.notoColorEmoji().fontFamily;
  return base.copyWith(
    textTheme: GoogleFonts.nunitoTextTheme(base.textTheme).apply(
      bodyColor: AppColors.tinta,
      displayColor: AppColors.tinta,
      fontFamilyFallback: [if (emoji != null) emoji],
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.terracota,
        minimumSize: const Size.fromHeight(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.terracota,
        side: const BorderSide(color: AppColors.terracota, width: 1.5),
        minimumSize: const Size.fromHeight(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.chipOn,
    ),
  );
}
