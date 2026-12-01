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

  static TextStyle brandWordmark({
    required bool isDark,
    double fontSize = 22,
    Color? color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: isDark ? -0.35 : -0.45,
      height: 1.15,
      color: color ?? (isDark ? AppColors.gold : AppColors.primary),
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle heroTitle({
    required bool isWide,
    Color? color,
  }) {
    return TextStyle(
      color: color ?? AppColors.darkTextPrimary,
      fontSize: isWide ? 23 : 19,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
      height: 1.2,
      fontFamilyFallback: ethiopicFallbacks,
      shadows: const [
        Shadow(
          color: AppColors.shadowDark,
          blurRadius: 4,
        ),
      ],
    );
  }

  static TextStyle heroSubtitle({
    required bool isWide,
    Color? color,
  }) {
    return TextStyle(
      color: color ?? AppColors.darkTextPrimary.withValues(alpha: 0.95),
      fontSize: isWide ? 14.5 : 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.42,
      fontFamilyFallback: ethiopicFallbacks,
      shadows: const [
        Shadow(
          color: AppColors.shadowDark,
          blurRadius: 6,
          offset: Offset(0, 1),
        ),
      ],
    );
  }

  static TextStyle displayTitle(
    BuildContext context, {
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w900,
      letterSpacing: isDark ? -0.35 : -0.45,
      height: 1.22,
      color: color ??
          (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle pageTitle(
    BuildContext context, {
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w800,
      letterSpacing: isDark ? -0.25 : -0.35,
      height: 1.25,
      color: color ??
          (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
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

  static TextStyle listTitle(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 15,
      fontWeight: fontWeight,
      letterSpacing: isDark ? 0.0 : -0.1,
      height: 1.35,
      color: color ??
          (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle cardTitle(
    BuildContext context, {
    Color? color,
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w700,
    double height = 1.34,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: isDark ? 0.06 : -0.05,
      height: height,
      color: color ??
          (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle amharicSubtitle(
    BuildContext context, {
    Color? color,
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: 0.05,
      height: 1.45,
      color: color ??
          (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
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

  static TextStyle bodyCompact(
    BuildContext context, {
    Color? color,
    double fontSize = 14,
    FontWeight? fontWeight,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight ?? (isDark ? FontWeight.w500 : FontWeight.w400),
      letterSpacing: isDark ? 0.1 : 0.0,
      height: isDark ? 1.52 : 1.46,
      color: color ??
          (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle metadata(
    BuildContext context, {
    Color? color,
    bool tabular = false,
    FontWeight? fontWeight,
    double fontSize = 12,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight ?? (isDark ? FontWeight.w500 : FontWeight.w400),
      letterSpacing: isDark ? 0.12 : 0.05,
      height: 1.38,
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

  static TextStyle price(
    BuildContext context, {
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: -0.3,
      height: 1.2,
      color: color ?? (isDark ? AppColors.gold : AppColors.primary),
      fontFeatures: tabularFeatures,
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle metricValue(
    BuildContext context, {
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w900,
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: -0.4,
      height: 1.18,
      color: color ??
          (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      fontFeatures: tabularFeatures,
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextStyle badge({
    required Color color,
    double fontSize = 11,
    double letterSpacing = 0.3,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: letterSpacing,
      height: 1.2,
      color: color,
      fontFeatures: tabularFeatures,
      fontFamilyFallback: ethiopicFallbacks,
    );
  }

  static TextTheme buildTextTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final muted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w900,
        letterSpacing: isDark ? -0.4 : -0.5,
        height: 1.18,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        letterSpacing: isDark ? -0.35 : -0.45,
        height: 1.22,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: isDark ? -0.25 : -0.35,
        height: 1.25,
        color: primary,
        fontFamilyFallback: ethiopicFallbacks,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: isDark ? -0.2 : -0.3,
        height: 1.28,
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
