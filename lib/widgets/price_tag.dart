import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_typography.dart';

class PriceTag extends StatelessWidget {
  final double price;
  final double? originalPrice;
  final double fontSize;
  final bool isLarge;
  final String currency;

  const PriceTag({
    super.key,
    required this.price,
    this.originalPrice,
    this.fontSize = 14,
    this.isLarge = false,
    this.currency = 'ETB',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formatter = NumberFormat('#,##0.00');
    final formattedPrice = formatter.format(price);
    final hasDiscount = originalPrice != null && originalPrice! > price;
    final strikeFontSize = math.max(11.0, fontSize * 0.85);

    if (isLarge) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(
            '$formattedPrice $currency',
            style: AppTypography.price(
              context,
              fontSize: fontSize * 1.3,
            ),
          ),
          if (hasDiscount)
            Text(
              '${formatter.format(originalPrice!)} $currency',
              style: TextStyle(
                fontSize: math.max(12.0, fontSize * 0.9),
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                decoration: TextDecoration.lineThrough,
                fontFeatures: AppTypography.tabularFeatures,
                fontFamilyFallback: AppTypography.ethiopicFallbacks,
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$formattedPrice $currency',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.price(
            context,
            fontSize: fontSize,
          ),
        ),
        if (hasDiscount)
          Text(
            '${formatter.format(originalPrice!)} $currency',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: strikeFontSize,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              decoration: TextDecoration.lineThrough,
              fontFeatures: AppTypography.tabularFeatures,
              fontFamilyFallback: AppTypography.ethiopicFallbacks,
            ),
          ),
      ],
    );
  }
}
