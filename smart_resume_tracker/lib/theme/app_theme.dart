import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/job_application_model.dart';

class AppTheme {
  // --- TaskFlow Inspired Palette ---
  static const Color primary = Color(0xFF936DFF); 
  static const Color bgPurple = Color(0xFF936DFF);
  static const Color scaffoldBg = Color(0xFFF8F9FE); 
  
  static const Color cardBg = Colors.white;
  static const Color inputBg = Color(0xFFF3F4F9); 
  
  static const Color textDark = Color(0xFF1E1E2C);
  static const Color textGrey = Color(0xFF8E8E93);
  static const Color divider = Color(0xFFE5E5EA);

  // Compatibility aliases to fix build errors
  static const Color surface = Colors.white;
  static const Color bgDark = Color(0xFF936DFF); 
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color secondary = Color(0xFF14B8A6);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: scaffoldBg,
      primaryColor: primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: cardBg,
      ),
      textTheme: GoogleFonts.outfitTextTheme().copyWith(
        displayLarge: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white),
        titleLarge: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: textDark),
        bodyLarge: GoogleFonts.outfit(fontSize: 16, color: textDark),
        bodyMedium: GoogleFonts.outfit(fontSize: 14, color: textGrey),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 8,
        shadowColor: primary.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputBg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: primary, width: 1.5)),
        hintStyle: GoogleFonts.outfit(color: textGrey, fontSize: 14),
        prefixIconColor: textGrey,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 4,
          textStyle: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 1),
        ),
      ),
    );
  }

  static Color statusColor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.applied: return const Color(0xFF5AC8FA);
      case ApplicationStatus.shortlisted: return const Color(0xFFFFCC00);
      case ApplicationStatus.interviewScheduled: return const Color(0xFF5856D6);
      case ApplicationStatus.rejected: return const Color(0xFFFF3B30);
      case ApplicationStatus.selected: return const Color(0xFF4CD964);
    }
  }
}
