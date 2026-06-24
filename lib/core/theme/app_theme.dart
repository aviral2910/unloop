import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFD4AF37), // Metallic Gold
        secondary: Color(0xFFB6B6B4), // Titanium
        tertiary: Color(0xFFFFFFFF), // Pure White
        surface: Color(0xFF18181B), // Zinc 900
        surfaceContainerHighest: Color(0xFF27272A), // Zinc 800
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        onSurface: Color(0xFFFAFAFA),
        error: Color(0xFFEF4444),
      ),
      scaffoldBackgroundColor: const Color(0xFF09090B), // Deep pure black (Zinc 950)
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
        bodyMedium: GoogleFonts.outfit(color: const Color(0xFFE4E4E7)),
        bodyLarge: GoogleFonts.outfit(color: const Color(0xFFE4E4E7)),
        headlineLarge: GoogleFonts.outfit(fontWeight: FontWeight.bold, letterSpacing: -1),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
