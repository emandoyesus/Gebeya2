import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_layout.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_typography.dart';
import '../../providers/product_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_filter_sheet.dart';
import '../../widgets/skeleton_loaders.dart';
import '../home/widgets/category_chips.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final currentQuery = context.read<ProductProvider>().searchQuery;
    _searchController.text = currentQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _sortButtonLabel(AppStrings s, ProductSortOption option) {
    return switch (option) {
      ProductSortOption.featured => s.tr('Sort', 'ደርድር'),
      ProductSortOption.priceLowToHigh => s.tr('Sort: Price Low–High', 'ዋጋ፡ ዝቅተኛ–ከፍተኛ'),
      ProductSortOption.priceHighToLow => s.tr('Sort: Price High–Low', 'ዋጋ፡ ከፍተኛ–ዝቅተኛ'),
      ProductSortOption.topRated => s.tr('Sort: Top Rated', 'ከፍተኛ ደረጃ'),
      ProductSortOption.nameAsc => s.tr('Sort: A–Z', 'ስም፡ A–Z'),
    };
  }

  void _showSortBottomSheet(BuildContext context, ProductProvider provider) {
    showModalBottomSheet(
      context: context,
      constraints: const BoxConstraints(maxWidth: 640),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final s = AppStrings.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    s.sortProductsBy,
                    style: AppTypography.sectionHeading(context),
                  ),
                ),
                const SizedBox(height: 12),
                _buildSortOption(
                  context,
                  s.sortFeatured,
                  ProductSortOption.featured,
                  provider,
                ),
                _buildSortOption(
                  context,
                  s.sortPriceLowHigh,
                  ProductSortOption.priceLowToHigh,
                  provider,
                ),
                _buildSortOption(
                  context,
                  s.sortPriceHighLow,
                  ProductSortOption.priceHighToLow,
                  provider,
                ),
                _buildSortOption(
                  context,
                  s.sortTopRated,
                  ProductSortOption.topRated,
                  provider,
                ),
                _buildSortOption(
                  context,
                  s.sortNameAsc,
                  ProductSortOption.nameAsc,
                  provider,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSortOption(
    BuildContext context,
    String title,
    ProductSortOption option,
    ProductProvider provider,
  ) {
    final isSelected = provider.sortOption == option;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      title: Text(
        title,
        style: AppTypography.listTitle(
          context,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected
              ? (isDark ? AppColors.primaryLight : AppColors.primary)
              : null,
        ),
      ),
      trailing: isSelected
          ? Icon(
              Icons.check_circle_rounded,
              color: isDark ? AppColors.primaryLight : AppColors.primary,
            )
          : null,
      onTap: () {
        provider.setSortOption(option);
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = AppStrings.of(context);
    final productProvider = context.watch<ProductProvider>();
    final products = productProvider.filteredProducts;
    final isLoading = productProvider.isLoading;
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;
    final activeFilterCount = productProvider.activeFilterCount;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(s.exploreAndSearch),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            tooltip: s.sortProducts,
            onPressed: () => _showSortBottomSheet(context, productProvider),
          ),
        ],
      ),
      body: AdaptiveCenteredContainer(
        maxWidth: AppLayout.maxShellWidth,
        child: Column(
          children: [
            // Search input bar + Filter button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      maxLength: 80,
                      buildCounter: (_,
                              {required currentLength,
                              required isFocused,
                              maxLength}) =>
                          null,
                      onChanged: (val) => productProvider.setSearchQuery(val),
                      decoration: InputDecoration(
                        hintText: s.searchPlaceholder,
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: activeAccent,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                tooltip: s.tr('Clear search', 'ፍለጋ አጽዳ'),
                                onPressed: () {
                                  _searchController.clear();
                                  productProvider.setSearchQuery('');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Semantics(
                    button: true,
                    label: activeFilterCount > 0
                        ? '${s.filterProducts} ($activeFilterCount)'
                        : s.filterProducts,
                    child: Material(
                      color: activeFilterCount > 0
                          ? activeAccent
                          : (isDark ? AppColors.darkCard : AppColors.lightSurface),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => ProductFilterSheet.show(context),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: activeFilterCount > 0
                                  ? activeAccent
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder),
                            ),
                          ),
                          child: Center(
                            child: Badge(
                              isLabelVisible: activeFilterCount > 0,
                              label: Text('$activeFilterCount'),
                              backgroundColor: isDark
                                  ? AppColors.onGold
                                  : AppColors.gold,
                              textColor: isDark
                                  ? AppColors.gold
                                  : AppColors.onGold,
                              child: Icon(
                                Icons.tune_rounded,
                                color: activeFilterCount > 0
                                    ? (isDark
                                        ? AppColors.onGold
                                        : AppColors.goldLight)
                                    : activeAccent,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 6),

            // Categories filter chips
            const CategoryChips(),

            // Active filter summary strip
            if (productProvider.hasActiveFilters) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    if (productProvider.onlyDiscounted)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InputChip(
                          label: Text(s.onSale),
                          onDeleted: () => productProvider.setOnlyDiscounted(false),
                        ),
                      ),
                    if (productProvider.onlyInStock)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InputChip(
                          label: Text(s.inStock),
                          onDeleted: () => productProvider.applyFilters(
                            categoryId: productProvider.selectedCategoryId,
                            minPrice: productProvider.minPrice,
                            maxPrice: productProvider.maxPrice,
                            onlyDiscounted: productProvider.onlyDiscounted,
                            onlyInStock: false,
                            minRating: productProvider.minRating,
                            sortOption: productProvider.sortOption,
                          ),
                        ),
                      ),
                    if (productProvider.minPrice != null ||
                        productProvider.maxPrice != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InputChip(
                          label: Text(
                            'ETB ${(productProvider.minPrice ?? 0).round()}–${productProvider.maxPrice?.round() ?? s.tr('Max', 'ከፍተኛ')}',
                          ),
                          onDeleted: () => productProvider.applyFilters(
                            categoryId: productProvider.selectedCategoryId,
                            minPrice: null,
                            maxPrice: null,
                            onlyDiscounted: productProvider.onlyDiscounted,
                            onlyInStock: productProvider.onlyInStock,
                            minRating: productProvider.minRating,
                            sortOption: productProvider.sortOption,
                          ),
                        ),
                      ),
                    if (productProvider.minRating != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InputChip(
                          label: Text('${productProvider.minRating!.toStringAsFixed(1)}★+'),
                          onDeleted: () => productProvider.applyFilters(
                            categoryId: productProvider.selectedCategoryId,
                            minPrice: productProvider.minPrice,
                            maxPrice: productProvider.maxPrice,
                            onlyDiscounted: productProvider.onlyDiscounted,
                            onlyInStock: productProvider.onlyInStock,
                            minRating: null,
                            sortOption: productProvider.sortOption,
                          ),
                        ),
                      ),
                    ActionChip(
                      label: Text(s.clearAll),
                      onPressed: () {
                        _searchController.clear();
                        productProvider.resetFilters(clearSearch: true);
                      },
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),

            // Search feedback count
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isLoading
                        ? s.loading
                        : s.resultCountLabel(products.length),
                    style: AppTypography.metadata(
                      context,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      tabular: true,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showSortBottomSheet(context, productProvider),
                    style: TextButton.styleFrom(
                      foregroundColor: productProvider.sortOption != ProductSortOption.featured
                          ? activeAccent
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                    ),
                    icon: const Icon(Icons.swap_vert_rounded, size: 16),
                    label: Text(
                      _sortButtonLabel(s, productProvider.sortOption),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        fontFamilyFallback: AppTypography.ethiopicFallbacks,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Product Results with Skeleton Loader & Pull-to-Refresh
            Expanded(
              child: RefreshIndicator(
                color: activeAccent,
                backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightSurface,
                onRefresh: () async {
                  await productProvider.refreshProducts();
                },
                child: isLoading
                    ? const ProductGridSkeleton()
                    : products.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              EmptyStateWidget(
                                icon: Icons.search_off_rounded,
                                title: s.noMatchingProducts,
                                subtitle: _searchController.text.trim().isNotEmpty
                                    ? s.tr(
                                        'No items matched "${_searchController.text.trim()}". Try another keyword or clear your filters.',
                                        'ከ"${_searchController.text.trim()}" ጋር የሚዛመድ ምርት አልተገኘም። ሌላ ቃል ይሞክሩ ወይም ማጣሪያውን ያጽዱ።',
                                      )
                                    : s.noMatchingProductsSubtitle,
                                buttonText: s.clearFilters,
                                buttonIcon: Icons.filter_alt_off_outlined,
                                onButtonPressed: () {
                                  _searchController.clear();
                                  productProvider.resetFilters(clearSearch: true);
                                },
                              ),
                            ],
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              return GridView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                  vertical: 8.0,
                                ),
                                itemCount: products.length,
                                gridDelegate: AppLayout.productGridDelegate(
                                  constraints.maxWidth,
                                  textScaler: MediaQuery.textScalerOf(context),
                                ),
                                itemBuilder: (context, index) {
                                  return ProductCard(
                                    product: products[index],
                                    heroTag: 'explore_${products[index].id}',
                                  );
                                },
                              );
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
