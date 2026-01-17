import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData buildAppTheme() {
  const seed = Color(0xFF0D5C5A);
  const accent = Color(0xFFEE7A5C);
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: Brightness.light,
  ).copyWith(
    primary: const Color(0xFF0D5C5A),
    secondary: const Color(0xFF2B4C7E),
    tertiary: accent,
    surface: const Color(0xFFFFFCF7),
    background: const Color(0xFFF5F1EA),
  );

  final textTheme = GoogleFonts.spaceGroteskTextTheme().copyWith(
    displayLarge: GoogleFonts.playfairDisplay(
      fontWeight: FontWeight.w700,
      color: const Color(0xFF1F2A2E),
    ),
    displayMedium: GoogleFonts.playfairDisplay(
      fontWeight: FontWeight.w600,
      color: const Color(0xFF1F2A2E),
    ),
    titleLarge: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
    titleMedium: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600),
    bodyLarge: GoogleFonts.spaceGrotesk(),
    bodyMedium: GoogleFonts.spaceGrotesk(),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.background,
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      backgroundColor: Colors.transparent,
      foregroundColor: Color(0xFF1F2A2E),
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: const Color(0xFFFFFCF7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    dividerColor: const Color(0xFFE0DCD6),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFFFFCF7),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE2DED9)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE2DED9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF0D5C5A), width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: const BorderSide(color: Color(0xFF0D5C5A)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Color(0xFF1F2A2E),
      contentTextStyle: TextStyle(color: Colors.white),
    ),
  );
}
