import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AppColors {
  static const teal = Color(0xFF00786F);
  static const tealAccent = Color(0xFF009689);
  static const tealSoft = Color(0xFFF0FDFA);
  static const navy = Color(0xFF154066);
  static const bg = Color(0xFFF8FAFC);
  static const border = Color(0xFFE2E8F0);
  static const inputBorder = Color(0xFFD4E1E8);
  static const divider = Color(0xFFF1F5F9);
  static const text = Color(0xFF0F172B);
  static const textSecondary = Color(0xFF314158);
  static const muted = Color(0xFF62748E);
  static const subtle = Color(0xFF90A1B9);
  static const authMuted = Color(0xFF6A7F8F);
  static const authPlaceholder = Color(0xFF8A9BA8);
  static const amber = Color(0xFFFE9A00);
  static const amberText = Color(0xFFBB4D00);
  static const amberSoft = Color(0xFFFFFBEB);
  static const danger = Color(0xFFC10007);
  static const dangerDot = Color(0xFFFB2C36);
  static const dangerSoft = Color(0xFFFEF2F2);
  static const blue = Color(0xFF155DFC);
  static const blueText = Color(0xFF1447E6);
  static const blueSoft = Color(0xFFEFF6FF);
  static const purple = Color(0xFF7C3AED);
  static const purpleSoft = Color(0xFFF5F3FF);
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.teal,
        primary: AppColors.teal,
      ),
      scaffoldBackgroundColor: AppColors.bg,
    );

    return base.copyWith(
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bg,
        hintStyle: GoogleFonts.poppins(
          color: AppColors.authPlaceholder,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.teal, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.teal,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
    );
  }
}
