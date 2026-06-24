import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF06B6D4), // Ethereal Cyan
        secondary: Color(0xFFA855F7), // Ethereal Purple
        tertiary: Color(0xFF3B82F6), // Deep Blue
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
