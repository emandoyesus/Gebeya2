import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class GebeyaLogo extends StatelessWidget {
  final double size;
  final double? borderRadius;
  final bool showWordmark;
  final bool flat;
  final String semanticLabel;

  const GebeyaLogo({
    super.key,
    this.size = 36,
    this.borderRadius,
    this.showWordmark = false,
    this.flat = false,
    this.semanticLabel = 'Gebeya logo',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(
      borderRadius ?? (flat ? size / 2 : size * 0.25),
    );
    final image = ClipRRect(
      borderRadius: radius,
      child: Image.asset(
        showWordmark
            ? 'assets/images/gebeya_logo.png'
            : 'assets/images/gebeya_mark.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
        filterQuality: FilterQuality.high,
      ),
    );

    if (flat) {
      return SizedBox(
        width: size,
        height: size,
        child: image,
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: image,
    );
  }
}
