import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color bg = Color(0xFF120D1F);
  static const Color surface = Color(0xFF1C152E);
  static const Color input = Color(0xFF291F42);
  static const Color navBg = Color(0xFA1C152E);

  static const Color gradStart = Color(0xFF8C40FF);
  static const Color gradEnd = Color(0xFFE047AD);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF998CB8);
  static const Color textHint = Color(0xFF665C85);
  static const Color textAccent = Color(0xFFB26BFF);

  static const Color border = Color(0xFF2A1F40);
  static const Color borderActive = Color(0x8C8C40FF);

  static const Color beginner = Color(0xFF2ECC8A);
  static const Color intermediate = Color(0xFF8C40FF);
  static const Color pro = Color(0xFFFF9825);
  static const Color pink = Color(0xFFE047AD);

  static const Color divider = Color(0x4D665C85);
  static const Color online = Color(0xFF2ECC8A);

  static Color cardBorder = Colors.white.withOpacity(0.07);
  static Color filterInactive = Colors.white.withOpacity(0.07);
  static Color filterBorderInactive = Colors.white.withOpacity(0.10);
}

class AppGradients {
  static const LinearGradient brand = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.gradStart, AppColors.gradEnd],
  );

  static const LinearGradient bgTop = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x596117D1), AppColors.bg],
    stops: [0.0, 0.35],
  );

  static LinearGradient loginBg = LinearGradient(
    begin: const Alignment(-0.97, -0.26),
    end: const Alignment(0.97, 0.26),
    colors: [
      const Color(0xFF611AD1).withOpacity(0.55),
      AppColors.bg,
      AppColors.bg,
    ],
    stops: const [0.13, 0.50, 0.87],
  );

  static const LinearGradient accentLine = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0x00E047AD), Color(0xFF8C40FF), Color(0x00E047AD)],
    stops: [0.0, 0.5, 1.0],
  );
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        background: AppColors.bg,
        surface: AppColors.surface,
        primary: AppColors.gradStart,
        secondary: AppColors.gradEnd,
        onBackground: AppColors.textPrimary,
        onSurface: AppColors.textPrimary,
        onPrimary: Colors.white,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.input,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderActive, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 17),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1),
    );
  }
}
