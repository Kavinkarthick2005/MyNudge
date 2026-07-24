import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ── Midnight Precision palette ──────────────────────────────────────────────
  static const Color background      = Color(0xFF0A0A0A); // deepest black
  static const Color surface         = Color(0xFF131313);
  static const Color surfaceContainerLowest  = Color(0xFF0E0E0E);
  static const Color surfaceContainerLow     = Color(0xFF1C1B1B);
  static const Color surfaceContainer        = Color(0xFF201F1F);
  static const Color surfaceContainerHigh    = Color(0xFF2A2A2A);
  static const Color surfaceContainerHighest = Color(0xFF353534);
  static const Color surfaceBright   = Color(0xFF3A3939);

  static const Color onSurface        = Color(0xFFE5E2E1);
  static const Color onSurfaceVariant = Color(0xFFC1C6D7);
  static const Color outline          = Color(0xFF8B90A0);
  static const Color outlineVariant   = Color(0xFF414755);

  // Primary — soft periwinkle blue
  static const Color primary            = Color(0xFFADC6FF);
  static const Color primaryContainer   = Color(0xFF4B8EFF);
  static const Color onPrimary          = Color(0xFF002E69);
  static const Color onPrimaryContainer = Color(0xFF00285C);

  // Semantic
  static const Color error    = Color(0xFFFFB4AB);
  static const Color onError  = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF93000A);

  // Separator inside hero card
  static const Color separator = Color(0xFF2C2C2E);

  // Stat card accent colours (full opacity versions)
  static const Color accentBlue  = Color(0xFF4B8EFF);
  static const Color accentGreen = Color(0xFF93FFB2);
  static const Color accentRed   = Color(0xFFFFB4AB);
}

class AppTheme {
  // Keep these for any legacy references
  static const Color primaryBlue      = AppColors.primaryContainer;
  static const Color backgroundDark   = AppColors.background;
  static const Color surfaceDark      = AppColors.surfaceContainerLow;
  static const Color textLight        = AppColors.onSurface;
  static const Color textSecondaryDark = AppColors.onSurfaceVariant;
  static const Color backgroundLight  = Color(0xFFF2F2F7);
  static const Color surfaceLight     = Colors.white;
  static const Color textDark         = Color(0xFF1C1C1E);
  static const Color textSecondary    = Color(0xFF8E8E93);

  static ThemeData get darkTheme {
    final base = _hankenTextTheme(Brightness.dark);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary:              AppColors.primary,
        onPrimary:            AppColors.onPrimary,
        primaryContainer:     AppColors.primaryContainer,
        onPrimaryContainer:   AppColors.onPrimaryContainer,
        surface:              AppColors.surface,
        onSurface:            AppColors.onSurface,
        surfaceContainerLowest:  AppColors.surfaceContainerLowest,
        surfaceContainerLow:     AppColors.surfaceContainerLow,
        surfaceContainer:        AppColors.surfaceContainer,
        surfaceContainerHigh:    AppColors.surfaceContainerHigh,
        surfaceContainerHighest: AppColors.surfaceContainerHighest,
        onSurfaceVariant:     AppColors.onSurfaceVariant,
        outline:              AppColors.outline,
        outlineVariant:       AppColors.outlineVariant,
        error:                AppColors.error,
        onError:              AppColors.onError,
        errorContainer:       AppColors.errorContainer,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: base,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
        titleTextStyle: base.titleLarge?.copyWith(
          color: AppColors.onSurface,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryContainer,
        foregroundColor: AppColors.onPrimaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 4,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: AppColors.primaryContainer.withValues(alpha: 0.2),
        labelStyle: const TextStyle(
          fontFamily: 'Hanken Grotesk',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        side: const BorderSide(color: AppColors.outlineVariant),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.separator,
        thickness: 1,
        space: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.onSurfaceVariant,
      ),
    );
  }

  static ThemeData get lightTheme {
    final base = _getTextTheme(Brightness.light);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryContainer,
        surface: backgroundLight,
        onSurface: textDark,
        surfaceContainer: surfaceLight,
      ),
      scaffoldBackgroundColor: backgroundLight,
      textTheme: base,
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundLight,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: textDark),
        titleTextStyle: base.titleLarge?.copyWith(
          color: textDark,
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryContainer,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 2,
      ),
      cardTheme: CardThemeData(
        color: surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.zero,
      ),
    );
  }

  // Hanken Grotesk via google_fonts
  static TextTheme _hankenTextTheme(Brightness brightness) {
    final Color text    = AppColors.onSurface;
    final Color subtext = AppColors.onSurfaceVariant;

    TextStyle hanken(double size, FontWeight weight, {double? letterSpacing, double? height, Color? color}) =>
        GoogleFonts.hankenGrotesk(
          fontSize: size,
          fontWeight: weight,
          letterSpacing: letterSpacing,
          height: height,
          color: color ?? text,
        );

    return TextTheme(
      displayLarge:   hanken(56, FontWeight.w700, letterSpacing: -1.12, height: 1.14),  // Hero clock
      displayMedium:  hanken(45, FontWeight.w700, letterSpacing: -0.5),
      displaySmall:   hanken(36, FontWeight.w600),
      headlineLarge:  hanken(32, FontWeight.w600, letterSpacing: -0.32, height: 1.25),
      headlineMedium: hanken(24, FontWeight.w600, height: 1.33),
      headlineSmall:  hanken(20, FontWeight.w600),
      titleLarge:     hanken(22, FontWeight.w600),
      titleMedium:    hanken(16, FontWeight.w600, letterSpacing: 0.15),
      titleSmall:     hanken(14, FontWeight.w500, letterSpacing: 0.1, color: subtext),
      bodyLarge:      hanken(18, FontWeight.w400, height: 1.56),
      bodyMedium:     hanken(16, FontWeight.w400, height: 1.5),
      bodySmall:      hanken(14, FontWeight.w400, height: 1.43, color: subtext),
      labelLarge:     hanken(14, FontWeight.w500, letterSpacing: 0.14),
      labelMedium:    hanken(12, FontWeight.w600, letterSpacing: 0.5),
      labelSmall:     hanken(11, FontWeight.w600, letterSpacing: 0.5),
    );
  }

  static TextTheme _getTextTheme(Brightness brightness) {
    if (!kIsWeb && Platform.isIOS) {
      final typography = Typography.material2021(platform: TargetPlatform.iOS);
      final textTheme  = brightness == Brightness.light ? typography.black : typography.white;
      return textTheme.apply(
        bodyColor:    brightness == Brightness.light ? textDark : AppColors.onSurface,
        displayColor: brightness == Brightness.light ? textDark : AppColors.onSurface,
      );
    }
    return GoogleFonts.hankenGroteskTextTheme().apply(
      bodyColor:    brightness == Brightness.light ? textDark : AppColors.onSurface,
      displayColor: brightness == Brightness.light ? textDark : AppColors.onSurface,
    );
  }
}
