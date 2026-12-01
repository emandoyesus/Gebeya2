import 'package:flutter/material.dart';

enum AppWindowSize { compact, medium, expanded }

class AppLayout {
  AppLayout._();

  static const double railBreakpoint = 720;
  static const double extendedRailBreakpoint = 1100;
  static const double twoPaneBreakpoint = 840;
  static const double checkoutTwoPaneBreakpoint = 900;

  static const double maxShellWidth = 1280;
  static const double maxDetailWidth = 1160;
  static const double maxSplitWidth = 1120;
  static const double maxSingleColumnWidth = 760;
  static const double maxFormWidth = 480;
  static const double maxSuccessWidth = 540;

  static AppWindowSize windowSizeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1024) return AppWindowSize.expanded;
    if (width >= 600) return AppWindowSize.medium;
    return AppWindowSize.compact;
  }

  static bool useNavigationRail(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= railBreakpoint;
  }

  static double textScaleExtraHeight(TextScaler textScaler) {
    final effectiveScale = textScaler.scale(1.0).clamp(1.0, 1.8);
    return (effectiveScale - 1.0) * 68.0;
  }

  static SliverGridDelegateWithFixedCrossAxisCount productGridDelegate(
    double availableWidth, {
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    final int crossAxisCount;
    final double baseAspectRatio;
    final double spacing;

    if (availableWidth >= 1120) {
      crossAxisCount = 5;
      baseAspectRatio = 0.70;
      spacing = 16;
    } else if (availableWidth >= 860) {
      crossAxisCount = 4;
      baseAspectRatio = 0.68;
      spacing = 16;
    } else if (availableWidth >= 600) {
      crossAxisCount = 3;
      baseAspectRatio = 0.65;
      spacing = 14;
    } else if (availableWidth < 340) {
      crossAxisCount = 2;
      baseAspectRatio = 0.56;
      spacing = 10;
    } else {
      crossAxisCount = 2;
      baseAspectRatio = 0.60;
      spacing = 14;
    }

    final extraHeight = textScaleExtraHeight(textScaler);
    if (extraHeight <= 0) {
      return SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: baseAspectRatio,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
      );
    }

    final usableWidth =
        (availableWidth - 32.0 - spacing * (crossAxisCount - 1))
            .clamp(120.0, double.infinity);
    final itemWidth = usableWidth / crossAxisCount;
    final baseHeight = itemWidth / baseAspectRatio;

    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: spacing,
      mainAxisSpacing: spacing,
      mainAxisExtent: baseHeight + extraHeight,
    );
  }
}

class AdaptiveCenteredContainer extends StatelessWidget {
  final double maxWidth;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AdaptiveCenteredContainer({
    super.key,
    required this.maxWidth,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );
  }
}
