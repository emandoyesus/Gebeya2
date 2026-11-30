import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static const List<String> ethiopicFallbacks = [
    'Noto Sans Ethiopic',
    'Nyala',
    'Abyssinica SIL',
  ];

  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle brandWordmark({required bool isDark}) {
    return TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w900,
      letterSpacing: isDark ? -0.35 : -0.45,
      height: 1.15,
      color: isDark ? AppColors.gold : AppColors.primary,
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle sectionHeading(
    BuildContext context, {
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w800,
      letterSpacing: isDark ? -0.15 : -0.25,
      height: 1.3,
      color: color ??
          (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle cardTitle(
    BuildContext context, {
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      letterSpacing: isDark ? 0.05 : -0.1,
      height: 1.35,
      color: color ??
          (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle bodyProse(
    BuildContext context, {
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 15,
      fontWeight: isDark ? FontWeight.w500 : FontWeight.w400,
      letterSpacing: isDark ? 0.12 : 0.0,
      height: isDark ? 1.62 : 1.56,
      color: color ??
          (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle metadata(
    BuildContext context, {
    Color? color,
    bool tabular = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 12,
      fontWeight: isDark ? FontWeight.w500 : FontWeight.w400,
      letterSpacing: isDark ? 0.12 : 0.05,
      height: 1.35,
      color: color ?? (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
      fontFeatures: tabular ? tabularFeatures : null,
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle tabular(
    TextStyle base,
  ) {
    return base.copyWith(
      fontFeatures: tabularFeatures,
      fontFamilyFallback: base.fontFamilyFallback ?? ethiopicFallbacks,
    );
  }

  static TextTheme buildTextTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final muted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return TextTheme(
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        letterSpacing: isDark ? -0.35 : -0.45,
        height: 1.22,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: isDark ? -0.3 : -0.4,
        height: 1.25,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: isDark ? -0.25 : -0.35,
        height: 1.25,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      titleMedium: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        letterSpacing: isDark ? -0.15 : -0.25,
        height: 1.3,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: isDark ? 0.05 : -0.1,
        height: 1.35,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: isDark ? FontWeight.w500 : FontWeight.w400,
        letterSpacing: isDark ? 0.12 : 0.0,
        height: isDark ? 1.62 : 1.56,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: isDark ? FontWeight.w500 : FontWeight.w400,
        letterSpacing: isDark ? 0.1 : 0.0,
        height: isDark ? 1.52 : 1.46,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: isDark ? FontWeight.w500 : FontWeight.w400,
        letterSpacing: isDark ? 0.12 : 0.05,
        height: 1.4,
        color: secondary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      labelLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        height: 1.25,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
        height: 1.25,
        color: secondary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.25,
        color: muted,
        fontFamilyFallback: ethiopicFallbacks,
      ),
    );
  }
}
