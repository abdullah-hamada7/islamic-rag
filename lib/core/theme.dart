import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";

ThemeData buildAppTheme() {
  const seed = Color(0xFF2F2A1F);
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: Brightness.light,
  ).copyWith(
    primary: const Color(0xFF3B2F1E),
    secondary: const Color(0xFF8B6A3D),
    surface: const Color(0xFFF4EEE3),
    background: const Color(0xFFF7F2EA),
    tertiary: const Color(0xFFB88C4A),
  );

  return ThemeData(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.background,
    textTheme: GoogleFonts.literataTextTheme(),
    useMaterial3: true,
  );
}
