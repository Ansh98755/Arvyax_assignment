import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: const Color(0xFF1E212A),
      scaffoldBackgroundColor: const Color(0xFFF7F7F7),
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: const TextStyle(color: Color(0xFF1E212A), fontSize: 32, fontWeight: FontWeight.bold),
        bodyLarge: const TextStyle(color: Color(0xFF333333), fontSize: 16),
        bodyMedium: const TextStyle(color: Color(0xFF666666), fontSize: 14),
      ),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF1E212A),
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF7F7F7),
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF1E212A)),
        titleTextStyle: TextStyle(color: Color(0xFF1E212A), fontSize: 20, fontWeight: FontWeight.w600),
      ),
      useMaterial3: true,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: Colors.white,
      scaffoldBackgroundColor: const Color(0xFF0F0F13),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
        bodyLarge: const TextStyle(color: Color(0xFFE0E0E0), fontSize: 16),
        bodyMedium: const TextStyle(color: Color(0xFFA0A0A0), fontSize: 14),
      ),
      colorScheme: const ColorScheme.dark(
        primary: Colors.white,
        surface: Color(0xFF1C1C22),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0F0F13),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
      ),
      useMaterial3: true,
    );
  }
}
