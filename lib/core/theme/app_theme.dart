import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  static ThemeData light() => _build(
        brightness: Brightness.light,
        background: AppColors.cream,
        surface: AppColors.paper,
        onSurface: AppColors.ink,
        muted: AppColors.muted,
      );

  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        background: AppColors.night,
        surface: AppColors.nightSurface,
        onSurface: AppColors.nightInk,
        muted: AppColors.nightMuted,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color onSurface,
    required Color muted,
  }) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: isDark ? AppColors.gold : AppColors.primary,
      onPrimary: isDark ? AppColors.night : Colors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.night,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: muted,
      outlineVariant: isDark ? const Color(0xFF263345) : AppColors.divider,
    );
    final fontFamily = GoogleFonts.ibmPlexSansArabic().fontFamily;
    final textTheme = ThemeData(brightness: brightness, fontFamily: fontFamily)
        .textTheme
        .apply(bodyColor: onSurface, displayColor: onSurface);

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: AppColors.gold.withValues(alpha: 0.25),
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }

  static TextStyle quran(BuildContext context, {double size = 24}) {
    return GoogleFonts.amiriQuran(
      fontSize: size,
      height: 2.1,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }
}
