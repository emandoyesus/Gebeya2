import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_layout.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_typography.dart';
import '../../models/product.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/app_image.dart';
import '../../widgets/empty_state_widget.dart';
import '../details/product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  final Function(int tabIndex)? onNavigateTab;

  static final NumberFormat _currencyFormat = NumberFormat('#,##0.00');

  const WishlistScreen({super.key, this.onNavigateTab});

  void _addAllToCart(BuildContext context, List<Product> favorites) {
    final s = AppStrings.read(context);
    final cart = context.read<CartProvider>();
    for (final product in favorites) {
      cart.addItem(product);
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          s.tr(
            'Added ${s.itemCountLabel(favorites.length)} to your cart.',
            '${s.itemCountLabel(favorites.length)} ወደ ጋሪዎ ተጨምረዋል።',
          ),
        ),
        behavior: SnackBarBehavior.floating,
        action: onNavigateTab == null
            ? null
            : SnackBarAction(
                label: s.viewCart,
                onPressed: () => onNavigateTab!(1),
              ),
      ),
    );
  }

  void _addSingleToCart(BuildContext context, Product product) {
    final s = AppStrings.read(context);
    final name = s.productName(product);
    context.read<CartProvider>().addItem(product);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          s.tr(
            'Added "$name" to your cart.',
            '"$name" ወደ ጋሪዎ ተጨምሯል።',
          ),
        ),
        behavior: SnackBarBehavior.floating,
        action: onNavigateTab == null
            ? null
            : SnackBarAction(
                label: s.viewCart,
                onPressed: () => onNavigateTab!(1),
              ),
      ),
    );
  }

  void _confirmClearWishlist(
    BuildContext context,
    WishlistProvider wishlist,
    bool isDark,
  ) {
    final s = AppStrings.read(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.clearWishlistTitle),
        content: Text(s.clearWishlistConfirm(wishlist.count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.keepItems),
          ),
          TextButton(
            onPressed: () {
              wishlist.clearWishlist();
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.forError(isDark: isDark),
            ),
            child: Text(s.removeAll),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = AppStrings.of(context);
    final wishlist = context.watch<WishlistProvider>();
    final cart = context.watch<CartProvider>();
    final favorites = wishlist.favorites;
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;
    final badgeColor = AppColors.forError(isDark: isDark);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Row(
          children: [
            Text(s.myWishlist),
            if (favorites.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${favorites.length}',
                  style: AppTypography.badge(
                    color: badgeColor,
                    fontSize: 12,
                    letterSpacing: 0.0,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (favorites.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: s.clearWishlist,
              onPressed: () => _confirmClearWishlist(context, wishlist, isDark),
            ),
        ],
      ),
      body: favorites.isEmpty
          ? RefreshIndicator(
              color: activeAccent,
              backgroundColor:
                  isDark ? AppColors.darkElevated : AppColors.lightSurface,
              onRefresh: () => context.read<ProductProvider>().refreshProducts(),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: EmptyStateWidget(
                        icon: Icons.favorite_border_rounded,
                        title: s.wishlistEmptyTitle,
                        subtitle: s.wishlistEmptySubtitle,
                        buttonText: s.exploreCollection,
                        onButtonPressed: () {
                          onNavigateTab?.call(0); // Navigate to Home (index 0)
                        },
                      ),
                    ),
                  );
                },
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final isTwoPane =
                    constraints.maxWidth >= AppLayout.twoPaneBreakpoint;
                if (isTwoPane) {
                  return RefreshIndicator(
                    color: activeAccent,
                    backgroundColor:
                        isDark ? AppColors.darkElevated : AppColors.lightSurface,
                    onRefresh: () =>
                        context.read<ProductProvider>().refreshProducts(),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      child: AdaptiveCenteredContainer(
                        maxWidth: AppLayout.maxSplitWidth,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: favorites.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  return _buildWishlistItemCard(
                                    context,
                                    favorites[index],
                                    wishlist,
                                    cart,
                                    isDark,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 5,
                              child: _buildSummaryBar(
                                context,
                                favorites,
                                isDark,
                                asCard: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        color: activeAccent,
                        backgroundColor: isDark
                            ? AppColors.darkElevated
                            : AppColors.lightSurface,
                        onRefresh: () =>
                            context.read<ProductProvider>().refreshProducts(),
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: favorites.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _buildWishlistItemCard(
                              context,
                              favorites[index],
                              wishlist,
                              cart,
                              isDark,
                            );
                          },
                        ),
                      ),
                    ),
                    _buildSummaryBar(context, favorites, isDark),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildWishlistItemCard(
    BuildContext context,
    Product product,
    WishlistProvider wishlist,
    CartProvider cart,
    bool isDark,
  ) {
    final s = AppStrings.of(context);
    final displayName = s.productName(product);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final heroTag = 'wishlist_${product.id}';
    final inCartCount = cart.itemList
        .where((item) => item.product.id == product.id)
        .fold<int>(0, (sum, item) => sum + item.quantity);
    final successColor = AppColors.forSuccess(isDark: isDark);
    final errorColor = AppColors.forError(isDark: isDark);
    final activeAccent = isDark ? AppColors.primaryLight : AppColors.primary;

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Material(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(
                  productId: product.id,
                  heroTag: heroTag,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: Hero(
                      tag: heroTag,
                      child: AppImage(
                        imageUrl: product.imageUrls.isNotEmpty
                            ? product.imageUrls.first
                            : '',
                        fit: BoxFit.cover,
                        cacheWidth: (80 * dpr).round(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.cardTitle(context),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            tooltip: s.tr('Remove from wishlist', 'ከምኞት ዝርዝር አስወግድ'),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            color: isDark
                                ? AppColors.darkTextMuted
                                : AppColors.lightTextMuted,
                            onPressed: () =>
                                wishlist.removeFromWishlist(product.id),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: isDark
                                ? AppColors.warning
                                : AppColors.goldOnLight,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              inCartCount > 0
                                  ? '${product.rating.toStringAsFixed(1)} • ${product.inStock ? s.inStock : s.outOfStock} • ${s.tr('$inCartCount in cart', '$inCartCount በጋሪ')}'
                                  : '${product.rating.toStringAsFixed(1)} • ${product.inStock ? s.inStock : s.outOfStock}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.metadata(
                                context,
                                color: inCartCount > 0 ? successColor : null,
                              ),
                            ),
                          ),
                          if (product.hasDiscount) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: errorColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '-${product.discountPercentage}%',
                                style: AppTypography.badge(
                                  color: errorColor,
                                  fontSize: 10.5,
                                  letterSpacing: 0.0,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Price & Add to Cart action
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${_currencyFormat.format(product.price)} ETB',
                                style: AppTypography.price(
                                  context,
                                  fontSize: 15,
                                  color: activeAccent,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: product.inStock
                                ? () => _addSingleToCart(context, product)
                                : null,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              side: BorderSide(
                                color: activeAccent.withValues(alpha: 0.6),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 16,
                            ),
                            label: Text(
                              product.inStock ? s.addToCart : s.outOfStock,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryBar(
    BuildContext context,
    List<Product> favorites,
    bool isDark, {
    bool asCard = false,
  }) {
    final s = AppStrings.of(context);
    final totalValue =
        favorites.fold<double>(0.0, (sum, product) => sum + product.price);
    final totalSavings = favorites.fold<double>(
      0.0,
      (sum, product) =>
          sum +
          (product.hasDiscount && product.originalPrice != null
              ? (product.originalPrice! - product.price)
              : 0.0),
    );
    final availableItems =
        favorites.where((product) => product.inStock).toList();
    final activeAccent = isDark ? AppColors.primaryLight : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: asCard
          ? BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            )
          : BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    s.savedItems,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyCompact(context, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      s.itemCountLabel(favorites.length),
                      style: AppTypography.tabular(
                        AppTypography.cardTitle(
                          context,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (totalSavings > 0) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      s.activeDiscounts,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyCompact(
                        context,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.forSuccess(isDark: isDark),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        s.tr(
                          'Save ${_currencyFormat.format(totalSavings)} ETB',
                          '${_currencyFormat.format(totalSavings)} ብር ይቆጥቡ',
                        ),
                        style: AppTypography.price(
                          context,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forSuccess(isDark: isDark),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const Divider(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    s.totalValue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.listTitle(
                      context,
                      fontWeight: FontWeight.w800,
                    ).copyWith(fontSize: 16),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${_currencyFormat.format(totalValue)} ETB',
                      style: AppTypography.price(
                        context,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: activeAccent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: availableItems.isEmpty
                    ? null
                    : () => _addAllToCart(context, availableItems),
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                label: Text(
                  s.addAllToCartLabel(availableItems.length),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
