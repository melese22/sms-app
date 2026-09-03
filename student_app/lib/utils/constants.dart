import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppConstants {
  static const String appName = 'Finot Student';
}

class AppColors {
  AppColors._();

  static const primary = Color(0xFF1A237E);
  static const primaryDark = Color(0xFF0D1642);
  static const primaryLight = Color(0xFF3949AB);
  static const accent = Color(0xFF00BFA5);
  static const accentLight = Color(0xFF64FFDA);
  static const gold = Color(0xFFFFB300);
  static const goldLight = Color(0xFFFFD54F);

  static const background = Color(0xFFF0F2F5);
  static const surface = Color(0xFFFFFFFF);
  static const cardWhite = Color(0xFFFFFFFF);

  static const textPrimary = Color(0xFF1A1D26);
  static const textSecondary = Color(0xFF6B7280);
  static const textOnDark = Color(0xFFFFFFFF);
  static const textOnDarkMuted = Color(0xB3FFFFFF);

  static const divider = Color(0xFFE5E7EB);
  static const error = Color(0xFFE53935);
  static const success = Color(0xFF00C853);
  static const warning = Color(0xFFFFB300);

  static const shadow = Color(0x1A000000);
  static const shadowHeavy = Color(0x33000000);
}

class AppGradients {
  AppGradients._();

  static const primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
  );

  static const accent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00897B), AppColors.accent, AppColors.accentLight],
  );

  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF283593)],
  );

  static const gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8F00), AppColors.gold, AppColors.goldLight],
  );

  static const success = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2E7D32), AppColors.success, Color(0xFF69F0AE)],
  );

  static const error = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC62828), AppColors.error, Color(0xFFEF5350)],
  );

  static const login = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF1E88E5)],
  );

  static const surface = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.surface, AppColors.background],
  );
}

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get small => [
        const BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
      ];

  static List<BoxShadow> get medium => [
        const BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: Offset(0, 4)),
      ];

  static List<BoxShadow> get large => [
        const BoxShadow(color: AppColors.shadowHeavy, blurRadius: 24, offset: Offset(0, 8)),
      ];

  static List<BoxShadow> colored(Color color) => [
        BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 4)),
      ];
}

class AppTextStyles {
  AppTextStyles._();

  static TextStyle h1 = GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static TextStyle h2 = GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
  );

  static TextStyle h3 = GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle subtitle1 = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle subtitle2 = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static TextStyle body1 = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static TextStyle body2 = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static TextStyle caption = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static TextStyle button = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  static TextStyle buttonSmall = GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  static TextStyle onDark = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textOnDark,
  );

  static TextStyle onDarkBold = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textOnDark,
  );

  static TextStyle statValue = GoogleFonts.poppins(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textOnDark,
  );

  static TextStyle statLabel = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textOnDarkMuted,
  );
}
