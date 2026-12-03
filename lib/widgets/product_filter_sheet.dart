import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_typography.dart';
import '../providers/product_provider.dart';

class ProductFilterSheet extends StatefulWidget {
  final VoidCallback? onApplied;

  const ProductFilterSheet({super.key, this.onApplied});

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onApplied,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => ProductFilterSheet(onApplied: onApplied),
    );
  }

  @override
  State<ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends State<ProductFilterSheet> {
  static const double _maxSliderPrice = 220000;

  late String _categoryId;
  late RangeValues _priceRange;
  late bool _onlyDiscounted;
  late bool _onlyInStock;
  late double? _minRating;
  late ProductSortOption _sortOption;

  final NumberFormat _priceFormat = NumberFormat('#,##0');

  @override
  void initState() {
    super.initState();
    final provider = context.read<ProductProvider>();
    _categoryId = provider.selectedCategoryId;
    _priceRange = RangeValues(
      (provider.minPrice ?? 0).clamp(0, _maxSliderPrice).toDouble(),
      (provider.maxPrice ?? _maxSliderPrice).clamp(0, _maxSliderPrice).toDouble(),
    );
    _onlyDiscounted = provider.onlyDiscounted;
    _onlyInStock = provider.onlyInStock;
    _minRating = provider.minRating;
    _sortOption = provider.sortOption;
  }

  double? get _effectiveMinPrice => _priceRange.start > 0 ? _priceRange.start : null;
  double? get _effectiveMaxPrice =>
      _priceRange.end < _maxSliderPrice ? _priceRange.end : null;

  void _resetLocal() {
    setState(() {
      _categoryId = 'all';
      _priceRange = const RangeValues(0, _maxSliderPrice);
      _onlyDiscounted = false;
      _onlyInStock = false;
      _minRating = null;
      _sortOption = ProductSortOption.featured;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<ProductProvider>();
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;
    final onActiveAccent = isDark ? AppColors.onGold : AppColors.goldLight;
    final screenHeight = MediaQuery.sizeOf(context).height;

    final previewCount = provider.filterProducts(
      categoryId: _categoryId,
      searchQuery: provider.searchQuery,
      minPrice: _effectiveMinPrice,
      maxPrice: _effectiveMaxPrice,
      onlyDiscounted: _onlyDiscounted,
      onlyInStock: _onlyInStock,
      minRating: _minRating,
      sortOption: _sortOption,
    ).length;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: screenHeight * 0.88,
        ),
        child: Material(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                  child: Row(
                    children: [
                      Icon(Icons.tune_rounded, color: activeAccent, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Filter & Sort',
                          style: AppTypography.sectionHeading(context),
                        ),
                      ),
                      TextButton(
                        onPressed: _resetLocal,
                        child: const Text('Reset'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Close',
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category
                        Text(
                          'Category',
                          style: AppTypography.cardTitle(context, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: provider.categories.map((cat) {
                            final selected = _categoryId == cat.id;
                            return ChoiceChip(
                              label: Text(cat.name),
                              selected: selected,
                              onSelected: (_) {
                                setState(() => _categoryId = cat.id);
                              },
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 20),

                        // Price Range
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Price Range (ETB)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.cardTitle(context, fontSize: 14),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _priceRange.start <= 0 &&
                                        _priceRange.end >= _maxSliderPrice
                                    ? 'Any price'
                                    : _priceRange.end >= _maxSliderPrice
                                        ? 'ETB ${_priceFormat.format(_priceRange.start.round())}+'
                                        : 'ETB ${_priceFormat.format(_priceRange.start.round())} – ETB ${_priceFormat.format(_priceRange.end.round())}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.metadata(
                                  context,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  tabular: true,
                                  color: activeAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        RangeSlider(
                          values: _priceRange,
                          min: 0,
                          max: _maxSliderPrice,
                          divisions: 44,
                          activeColor: activeAccent,
                          onChanged: (values) {
                            setState(() => _priceRange = values);
                          },
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildPricePresetChip('Any', 0, _maxSliderPrice),
                            _buildPricePresetChip('Under 5,000', 0, 5000),
                            _buildPricePresetChip('5,000 – 25,000', 5000, 25000),
                            _buildPricePresetChip('25,000+', 25000, _maxSliderPrice),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Deals & Stock
                        Text(
                          'Deals & Availability',
                          style: AppTypography.cardTitle(context, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilterChip(
                              label: const Text('On Sale Only'),
                              selected: _onlyDiscounted,
                              onSelected: (val) {
                                setState(() => _onlyDiscounted = val);
                              },
                            ),
                            FilterChip(
                              label: const Text('In Stock Only'),
                              selected: _onlyInStock,
                              onSelected: (val) {
                                setState(() => _onlyInStock = val);
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Minimum Rating
                        Text(
                          'Minimum Rating',
                          style: AppTypography.cardTitle(context, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('Any Rating'),
                              selected: _minRating == null,
                              onSelected: (_) => setState(() => _minRating = null),
                            ),
                            ChoiceChip(
                              label: const Text('4.0★ & up'),
                              selected: _minRating == 4.0,
                              onSelected: (_) => setState(() => _minRating = 4.0),
                            ),
                            ChoiceChip(
                              label: const Text('4.5★ & up'),
                              selected: _minRating == 4.5,
                              onSelected: (_) => setState(() => _minRating = 4.5),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Sort By
                        Text(
                          'Sort By',
                          style: AppTypography.cardTitle(context, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildSortChip('Featured', ProductSortOption.featured),
                            _buildSortChip('Price: Low–High', ProductSortOption.priceLowToHigh),
                            _buildSortChip('Price: High–Low', ProductSortOption.priceHighToLow),
                            _buildSortChip('Top Rated', ProductSortOption.topRated),
                            _buildSortChip('A–Z', ProductSortOption.nameAsc),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: activeAccent,
                            foregroundColor: onActiveAccent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            provider.applyFilters(
                              categoryId: _categoryId,
                              minPrice: _effectiveMinPrice,
                              maxPrice: _effectiveMaxPrice,
                              onlyDiscounted: _onlyDiscounted,
                              onlyInStock: _onlyInStock,
                              minRating: _minRating,
                              sortOption: _sortOption,
                            );
                            Navigator.pop(context);
                            widget.onApplied?.call();
                          },
                          child: Text(
                            'Show $previewCount ${previewCount == 1 ? 'Result' : 'Results'}',
                          ),
                        ),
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

  Widget _buildPricePresetChip(String label, double min, double max) {
    final isSelected = (_priceRange.start - min).abs() < 1 &&
        (_priceRange.end - max).abs() < 1;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _priceRange = RangeValues(min, max);
        });
      },
    );
  }

  Widget _buildSortChip(String label, ProductSortOption option) {
    return ChoiceChip(
      label: Text(label),
      selected: _sortOption == option,
      onSelected: (_) {
        setState(() => _sortOption = option);
      },
    );
  }
}
