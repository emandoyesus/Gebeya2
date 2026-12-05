import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../constants/app_typography.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/details/product_detail_screen.dart';
import 'app_image.dart';
import 'price_tag.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final String? heroTag;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = AppStrings.of(context);
    final displayName = s.productName(product);
    final wishlistProvider = context.watch<WishlistProvider>();
    final isFav = wishlistProvider.isFavorite(product.id);
    final effectiveHeroTag = heroTag ?? 'prod_hero_${product.id}';
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final isLargeText = MediaQuery.textScalerOf(context).scale(1.0) >= 1.25;
    final errorColor = AppColors.forError(isDark: isDark);
    final onErrorColor = isDark ? AppColors.onGold : AppColors.lightSurface;

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: Material(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
        onTap: onTap ??
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(
                    productId: product.id,
                    heroTag: effectiveHeroTag,
                  ),
                ),
              );
            },
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Stack with badges
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.25,
                  child: Hero(
                    tag: effectiveHeroTag,
                    child: AppImage(
                      imageUrl: product.imageUrls.isNotEmpty
                          ? product.imageUrls.first
                          : '',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      cacheWidth: (240 * dpr).round(),
                    ),
                  ),
                ),

                // Discount Badge
                if (product.hasDiscount)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: errorColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '-${product.discountPercentage}%',
                        style: AppTypography.badge(
                          color: onErrorColor,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),

                // Wishlist Button (44x44 touch target around 34x34 visual pill)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Semantics(
                    button: true,
                    label: isFav
                        ? s.tr(
                            'Remove $displayName from wishlist',
                            '$displayNameን ከምኞት ዝርዝር አስወግድ',
                          )
                        : s.tr(
                            'Add $displayName to wishlist',
                            '$displayNameን ወደ ምኞት ዝርዝር ጨምር',
                          ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          context.read<WishlistProvider>().toggleFavorite(product);
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isFav
                                    ? s.tr(
                                        'Removed from wishlist.',
                                        'ከምኞት ዝርዝር ተወግዷል።',
                                      )
                                    : s.tr(
                                        'Saved to wishlist.',
                                        'ወደ ምኞት ዝርዝር ተቀምጧል።',
                                      ),
                              ),
                              duration: const Duration(milliseconds: 1200),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(22),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkElevated.withValues(alpha: 0.92)
                                    : AppColors.lightSurface.withValues(alpha: 0.92),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder.withValues(alpha: 0.75),
                                  width: 1,
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 17,
                                  color: isFav
                                      ? errorColor
                                      : (isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextMuted),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(isLargeText ? 8.0 : 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Rating & Reviews
                        Row(
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 15,
                              color: isDark ? AppColors.gold : AppColors.goldOnLight,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              product.rating.toStringAsFixed(1),
                              style: AppTypography.metadata(
                                context,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                tabular: true,
                                color: isDark ? AppColors.gold : AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '(${product.reviewCount})',
                              style: AppTypography.metadata(
                                context,
                                fontSize: 11.5,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isLargeText ? 2 : 4),

                        // Title
                        Text(
                          displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle(
                            context,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.28,
                          ),
                        ),
                      ],
                    ),

                    // Price & Add to Cart Action
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: PriceTag(
                            price: product.price,
                            originalPrice: product.originalPrice,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: Semantics(
                            button: true,
                            label: s.tr(
                              'Add $displayName to cart',
                              '$displayNameን ወደ ጋሪ ጨምር',
                            ),
                            child: Material(
                              color: isDark ? AppColors.gold : AppColors.primary,
                              borderRadius: BorderRadius.circular(11),
                              child: InkWell(
                                onTap: () {
                                  context.read<CartProvider>().addItem(product);
                                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        s.tr(
                                          'Added $displayName to cart.',
                                          '$displayName ወደ ጋሪ ተጨምሯል።',
                                        ),
                                      ),
                                      duration: const Duration(milliseconds: 2200),
                                      behavior: SnackBarBehavior.floating,
                                      action: SnackBarAction(
                                        label: s.viewCart,
                                        textColor: isDark
                                            ? AppColors.gold
                                            : AppColors.goldLight,
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => const CartScreen(),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(11),
                                child: Center(
                                  child: Icon(
                                    Icons.add_shopping_cart_rounded,
                                    color: isDark ? AppColors.onGold : AppColors.goldLight,
                                    size: 19,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
