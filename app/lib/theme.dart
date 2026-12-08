import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const blanco = Color(0xFFFFFFFF);
  static const fondo = Color(0xFFF7F7F7);
  /// Verde del logo: color principal de la app.
  static const primario = Color(0xFF166534);
  /// Naranja del sol del logo: acentos.
  static const acento = Color(0xFFF7941D);
  static const tinta = Color(0xFF222222);
  static const gris = Color(0xFF6B6B6B);
  static const borde = Color(0xFFE8E8E8);
  static const grisClaro = Color(0xFFEEEEEE);
  static const verdeFondo = Color(0xFFDCEBDD);
  static const verde = Color(0xFF1F4D2B);
  static const tag = Color(0xFFFDF0DC);

  /// Fondo de los encabezados: blanco con una línea inferior.
  static const encabezado = BoxDecoration(color: blanco, border: Border(bottom: BorderSide(color: borde)));
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primario, surface: AppColors.fondo),
    scaffoldBackgroundColor: AppColors.fondo,
  );
  return base.copyWith(
    textTheme: GoogleFonts.nunitoTextTheme(base.textTheme).apply(
      bodyColor: AppColors.tinta,
      displayColor: AppColors.tinta,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primario,
        minimumSize: const Size.fromHeight(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primario,
        side: const BorderSide(color: AppColors.primario, width: 1.5),
        minimumSize: const Size.fromHeight(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: AppColors.blanco, surfaceTintColor: Colors.transparent),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.tag,
    ),
  );
}
