import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_typography.dart';
import '../../../providers/product_provider.dart';

class CategoryChips extends StatelessWidget {
  final VoidCallback? onCategorySelected;

  const CategoryChips({super.key, this.onCategorySelected});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final productProvider = context.watch<ProductProvider>();
    final categories = productProvider.categories;
    final selectedId = productProvider.selectedCategoryId;

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = cat.id == selectedId;
          final disableAnimations = MediaQuery.disableAnimationsOf(context);
          final chipColor = isSelected
              ? (isDark ? AppColors.gold : AppColors.primary)
              : (isDark ? AppColors.darkCard : AppColors.lightCard);
          final borderColor = isSelected
              ? Colors.transparent
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

          return Semantics(
            button: true,
            selected: isSelected,
            label:
                '${cat.name} category${cat.itemCount > 0 ? ', ${cat.itemCount} items' : ''}',
            child: Material(
              animationDuration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              color: chipColor,
              elevation: isSelected ? 2 : 0,
              shadowColor: (isDark ? AppColors.gold : AppColors.primary)
                  .withValues(alpha: 0.28),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: borderColor, width: 1),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  productProvider.setCategory(cat.id);
                  onCategorySelected?.call();
                },
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        cat.icon,
                        size: 18,
                        color: isSelected
                            ? (isDark ? AppColors.onGold : AppColors.goldLight)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        cat.name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w500,
                          letterSpacing: isDark ? 0.08 : 0.0,
                          fontFamilyFallback: AppTypography.ethiopicFallbacks,
                          color: isSelected
                              ? (isDark
                                  ? AppColors.onGold
                                  : AppColors.goldLight)
                              : (isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary),
                        ),
                      ),
                      if (cat.itemCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (isDark
                                    ? AppColors.onGold.withValues(alpha: 0.14)
                                    : AppColors.gold.withValues(alpha: 0.22))
                                : (isDark
                                    ? AppColors.darkElevated
                                    : AppColors.lightDivider),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${cat.itemCount}',
                            style: AppTypography.badge(
                              fontSize: 11,
                              letterSpacing: 0.0,
                              color: isSelected
                                  ? (isDark
                                      ? AppColors.onGold
                                      : AppColors.goldLight)
                                  : (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
