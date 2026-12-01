import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_layout.dart';
import '../../constants/app_typography.dart';
import '../../models/product.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/app_image.dart';
import '../../widgets/price_tag.dart';
import '../../widgets/product_card.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  final String? heroTag;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.heroTag,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedImageIndex = 0;
  String? _selectedColor;
  String? _selectedSize;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final productProvider = context.watch<ProductProvider>();
    final product = productProvider.findById(widget.productId);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product Details')),
        body: const Center(child: Text('This product is no longer available.')),
      );
    }

    final wishlistProvider = context.watch<WishlistProvider>();
    final isFav = wishlistProvider.isFavorite(product.id);
    final related = productProvider.getRelatedProducts(product);

    // Default variant selections
    if (_selectedColor == null && product.availableColors.isNotEmpty) {
      _selectedColor = product.availableColors.first;
    }
    if (_selectedSize == null && product.availableSizes.isNotEmpty) {
      _selectedSize = product.availableSizes.first;
    }

    final categoryLabel = productProvider.categories
            .where((c) => c.id == product.category)
            .map((c) => c.name)
            .firstOrNull ??
        product.category.replaceAll('_', ' ');

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          categoryLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppColors.forError(isDark: isDark) : null,
            ),
            tooltip: isFav ? 'Remove from wishlist' : 'Save to wishlist',
            onPressed: () {
              context.read<WishlistProvider>().toggleFavorite(product);
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isFav ? 'Removed from wishlist.' : 'Saved to wishlist.',
                  ),
                  duration: const Duration(milliseconds: 1200),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Copy product link',
            onPressed: () {
              Clipboard.setData(
                ClipboardData(text: 'https://gebeya.et/products/${product.id}'),
              );
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Copied link for "${product.name}".'),
                  duration: const Duration(milliseconds: 1400),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width < AppLayout.twoPaneBreakpoint
          ? _buildBottomBar(context, product, isDark)
          : null,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTwoPane = constraints.maxWidth >= AppLayout.twoPaneBreakpoint;

          final detailsContent = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                  // Rating & In-stock badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: (isDark ? AppColors.accent : AppColors.goldOnLight)
                                    .withValues(alpha: isDark ? 0.15 : 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: isDark ? AppColors.accent : AppColors.goldOnLight,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    product.rating.toStringAsFixed(1),
                                    style: AppTypography.metadata(
                                      context,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      tabular: true,
                                      color: isDark ? AppColors.gold : AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '${product.reviewCount} ${product.reviewCount == 1 ? 'review' : 'reviews'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyCompact(
                                  context,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.forSuccess(isDark: isDark).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: AppColors.forSuccess(isDark: isDark),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'In Stock',
                              style: AppTypography.badge(
                                color: AppColors.forSuccess(isDark: isDark),
                                fontSize: 12,
                                letterSpacing: 0.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Title & Amharic subtitle
                  Text(
                    product.name,
                    style: AppTypography.displayTitle(context).copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  if (product.nameAmharic.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      product.nameAmharic,
                      style: AppTypography.amharicSubtitle(context),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Price
                  PriceTag(
                    price: product.price,
                    originalPrice: product.originalPrice,
                    fontSize: 20,
                    isLarge: true,
                  ),
                  const SizedBox(height: 24),

                  if (isTwoPane) ...[
                    _buildPurchaseControls(context, product, isDark),
                    const SizedBox(height: 24),
                  ],

                  // Color Variants (if available)
                  if (product.availableColors.isNotEmpty) ...[
                    Text(
                      'Color: ${_selectedColor ?? ""}',
                      style: AppTypography.cardTitle(context),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: product.availableColors.map((color) {
                        final isSelected = _selectedColor == color;
                        return ChoiceChip(
                          label: Text(color),
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) setState(() => _selectedColor = color);
                          },
                          selectedColor: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? (isDark ? AppColors.onGold : AppColors.goldLight)
                                : null,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Size Variants (if available)
                  if (product.availableSizes.isNotEmpty) ...[
                    Text(
                      'Size / Option: ${_selectedSize ?? ""}',
                      style: AppTypography.cardTitle(context),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: product.availableSizes.map((size) {
                        final isSelected = _selectedSize == size;
                        return ChoiceChip(
                          label: Text(size),
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) setState(() => _selectedSize = size);
                          },
                          selectedColor: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? (isDark ? AppColors.onGold : AppColors.goldLight)
                                : null,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Description (constrained ~65ch measure on wide screens)
                  Text(
                    'About this item',
                    style: AppTypography.sectionHeading(context),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Text(
                      product.description,
                      style: AppTypography.bodyProse(context),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Specifications table
                  if (product.specifications.isNotEmpty) ...[
                    Text(
                      'Product Specifications',
                      style: AppTypography.sectionHeading(context),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: Column(
                        children: product.specifications.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 120,
                                  child: Text(
                                    entry.key,
                                    style: AppTypography.metadata(
                                      context,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    entry.value,
                                    style: AppTypography.tabular(
                                      AppTypography.bodyCompact(
                                        context,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.lightTextPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],

                  // Related Products
                  if (!isTwoPane && related.isNotEmpty) ...[
                    _buildRelatedProductsSection(context, related),
                  ],
            ],
          );

          if (isTwoPane) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: AdaptiveCenteredContainer(
                maxWidth: AppLayout.maxDetailWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: _buildImageGallery(product, isDark),
                          ),
                        ),
                        const SizedBox(width: 32),
                        Expanded(
                          flex: 6,
                          child: detailsContent,
                        ),
                      ],
                    ),
                    if (related.isNotEmpty) ...[
                      const SizedBox(height: 36),
                      _buildRelatedProductsSection(context, related),
                    ],
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageGallery(product, isDark),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: detailsContent,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRelatedProductsSection(
    BuildContext context,
    List<Product> related,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'You might also like',
          style: AppTypography.sectionHeading(context),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 286 +
              AppLayout.textScaleExtraHeight(MediaQuery.textScalerOf(context)),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: related.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              return SizedBox(
                width: 175,
                child: ProductCard(
                  product: related[index],
                  heroTag: 'related_${related[index].id}',
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildImageGallery(Product product, bool isDark) {
    if (product.imageUrls.isEmpty) return const SizedBox();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.1,
          child: Hero(
            tag: widget.heroTag ?? 'prod_hero_${product.id}',
            child: AnimatedSwitcher(
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
              child: AppImage(
                key: ValueKey<int>(_selectedImageIndex),
                imageUrl: product.imageUrls[_selectedImageIndex],
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        if (product.imageUrls.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: product.imageUrls.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final isSelected = index == _selectedImageIndex;
                return Semantics(
                  button: true,
                  selected: isSelected,
                  label: 'Product image ${index + 1} of ${product.imageUrls.length}',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _selectedImageIndex = index),
                      child: AnimatedContainer(
                        duration: disableAnimations
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? (isDark
                                    ? AppColors.primaryLight
                                    : AppColors.primary)
                                : Colors.transparent,
                            width: 2,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: (isDark
                                            ? AppColors.primaryLight
                                            : AppColors.primary)
                                        .withValues(alpha: 0.25),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: AppImage(
                            imageUrl: product.imageUrls[index],
                            fit: BoxFit.cover,
                            cacheWidth: (60 * dpr).round(),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPurchaseControls(
    BuildContext context,
    Product product,
    bool isDark,
  ) {
    return Row(
      children: [
        // Quantity stepper
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove, size: 18),
                tooltip: 'Decrease quantity',
                onPressed:
                    _quantity > 1 ? () => setState(() => _quantity -= 1) : null,
              ),
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Text(
                  '$_quantity',
                  key: ValueKey<int>(_quantity),
                  style: AppTypography.metricValue(
                    context,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add, size: 18),
                tooltip: 'Increase quantity',
                onPressed: () => setState(() => _quantity += 1),
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),

        // Add to Cart Button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              context.read<CartProvider>().addItem(
                    product,
                    quantity: _quantity,
                    selectedColor: _selectedColor,
                    selectedSize: _selectedSize,
                  );
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Added $_quantity × ${product.name} to your cart.'),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('Add to Cart'),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, Product product, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowDark.withValues(alpha: isDark ? 0.50 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: _buildPurchaseControls(context, product, isDark),
      ),
    );
  }
}
