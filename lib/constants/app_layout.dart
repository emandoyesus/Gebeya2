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

  static SliverGridDelegateWithFixedCrossAxisCount productGridDelegate(
    double availableWidth,
  ) {
    if (availableWidth >= 1120) {
      return const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        childAspectRatio: 0.70,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      );
    }
    if (availableWidth >= 860) {
      return const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.68,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      );
    }
    if (availableWidth >= 600) {
      return const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.65,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      );
    }
    if (availableWidth < 340) {
      return const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.56,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      );
    }
    return const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      childAspectRatio: 0.60,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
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
