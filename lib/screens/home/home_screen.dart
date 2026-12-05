import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_layout.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/gebeya_logo.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_filter_sheet.dart';
import '../../widgets/skeleton_loaders.dart';
import '../explore/explore_screen.dart';
import 'widgets/category_chips.dart';
import 'widgets/delivery_location_sheet.dart';
import 'widgets/hero_banner.dart';

class HomeScreen extends StatefulWidget {
  final Function(int tabIndex)? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _productsSectionKey = GlobalKey();
  final List<_HomeNotificationItem> _notifications = [
    const _HomeNotificationItem(
      title: 'Featured Picks Available',
      body: 'Explore new markdowns on CyberAcoustics headphones and Yirgacheffe coffee.',
      timeLabel: 'Just now',
      isRead: false,
    ),
  ];

  int get _unreadNotificationCount =>
      _notifications.where((item) => !item.isRead).length;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showNotificationsSheet() {
    setState(() {
      for (var i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;

    showModalBottomSheet(
      context: context,
      constraints: const BoxConstraints(maxWidth: 640),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final s = AppStrings.of(sheetContext);
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          s.notifications,
                          style: AppTypography.sectionHeading(context),
                        ),
                        if (_notifications.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              setState(() => _notifications.clear());
                              setModalState(() {});
                            },
                            child: Text(s.clearAll),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_notifications.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Row(
                          children: [
                            Icon(
                              Icons.notifications_off_outlined,
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                s.noNotifications,
                                style: AppTypography.bodyCompact(context),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._notifications.map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor:
                                activeAccent.withValues(alpha: 0.14),
                            child: Icon(
                              Icons.local_offer_outlined,
                              color: activeAccent,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            s.featuredNotificationTitle,
                            style: AppTypography.cardTitle(context),
                          ),
                          subtitle: Text(
                            s.featuredNotificationBody,
                            style: AppTypography.metadata(context),
                          ),
                          trailing: Text(
                            s.justNow,
                            style: AppTypography.metadata(context, fontSize: 11),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _scrollToProducts() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final keyContext = _productsSectionKey.currentContext;
      if (keyContext != null) {
        Scrollable.ensureVisible(
          keyContext,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic,
          alignment: 0.05,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = AppStrings.of(context);
    final productProvider = context.watch<ProductProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final isLoading = productProvider.isLoading;
    final featuredProducts = productProvider.featuredProducts;
    final filteredProducts = productProvider.filteredProducts;
    final activeFilterCount = productProvider.activeFilterCount;
    final firstName = user?.fullName.trim().split(RegExp(r'\s+')).firstOrNull;
    final hasSignedInName =
        user != null && firstName != null && firstName.isNotEmpty;
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;
    final hasLocation = locationProvider.hasSelectedLocation;
    final unreadCount = _unreadNotificationCount;
    final textScaler = MediaQuery.textScalerOf(context);
    final effectiveScale = textScaler.scale(1.0).clamp(1.0, 1.8);
    final toolbarHeight = 68.0 + (effectiveScale - 1.0) * 20.0;
    final carouselHeight = 280 + AppLayout.textScaleExtraHeight(textScaler);
    final isDetectingLocation = locationProvider.isDetecting;
    final headerLabel = hasSignedInName ? s.greetingName(firstName) : s.deliverTo;
    final locationDisplayText = isDetectingLocation && !hasLocation
        ? s.detectingLocation
        : (hasLocation
            ? locationProvider.displayLocation
            : s.tr('Select location', 'ቦታ ይምረጡ'));
    final labelColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final pinIcon = isDetectingLocation
        ? SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 1.8,
              color: activeAccent,
            ),
          )
        : Icon(
            hasLocation
                ? Icons.location_on_rounded
                : Icons.location_on_outlined,
            size: 15,
            color: hasLocation ? activeAccent : labelColor,
          );
    final chevronIcon = Icon(
      Icons.keyboard_arrow_down_rounded,
      size: 18,
      color: labelColor,
    );

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        toolbarHeight: toolbarHeight,
        titleSpacing: 16,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const GebeyaLogo(
              size: 32,
              flat: true,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                button: true,
                label:
                    '$headerLabel: $locationDisplayText. Change delivery location',
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => DeliveryLocationSheet.show(context),
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              headerLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.metadata(
                                context,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: labelColor,
                              ).copyWith(height: 1.2),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                pinIcon,
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    locationDisplayText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.cardTitle(
                                      context,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.22,
                                      color: hasLocation ? null : activeAccent,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                chevronIcon,
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              smallSize: 8,
              backgroundColor: isDark ? AppColors.gold : AppColors.goldOnLight,
              child: const Icon(Icons.notifications_none_rounded),
            ),
            tooltip: s.notifications,
            onPressed: _showNotificationsSheet,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: activeAccent,
        backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightSurface,
        onRefresh: () async {
          await context.read<ProductProvider>().refreshProducts();
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = constraints.maxWidth > AppLayout.maxShellWidth
                ? AppLayout.maxShellWidth
                : constraints.maxWidth;
            final horizontalInset = constraints.maxWidth > AppLayout.maxShellWidth
                ? (constraints.maxWidth - AppLayout.maxShellWidth) / 2
                : 0.0;

            return CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(
                    top: 8.0,
                    left: horizontalInset,
                    right: horizontalInset,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search bar with Filter button
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Material(
                            color: isDark
                                ? AppColors.darkCard
                                : AppColors.lightSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Semantics(
                                    button: true,
                                    label: 'Search products, brands',
                                    child: InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const ExploreScreen(),
                                          ),
                                        );
                                      },
                                      borderRadius:
                                          const BorderRadius.horizontal(
                                        left: Radius.circular(14),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 13,
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.search_rounded,
                                              color: activeAccent,
                                              size: 22,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                s.searchPlaceholder,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    AppTypography.bodyCompact(
                                                  context,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 24,
                                  color: isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder,
                                ),
                                Semantics(
                                  button: true,
                                  label: activeFilterCount > 0
                                      ? '${s.filterProducts} ($activeFilterCount)'
                                      : s.filterProducts,
                                  child: IconButton(
                                    tooltip: s.filterProducts,
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    icon: Badge(
                                      isLabelVisible: activeFilterCount > 0,
                                      label: Text('$activeFilterCount'),
                                      backgroundColor: activeAccent,
                                      textColor: isDark
                                          ? AppColors.onGold
                                          : AppColors.goldLight,
                                      child: Icon(
                                        Icons.tune_rounded,
                                        color: activeFilterCount > 0
                                            ? activeAccent
                                            : (isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.lightTextSecondary),
                                      ),
                                    ),
                                    onPressed: () {
                                      ProductFilterSheet.show(
                                        context,
                                        onApplied: _scrollToProducts,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Hero Promotional Carousel
                        HeroBanner(
                          onSelectCategory: (catId) {
                            productProvider.setCategory(catId);
                            _scrollToProducts();
                          },
                        ),

                        const SizedBox(height: 10),

                        // Categories Header & Chips
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  s.categories,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.sectionHeading(context),
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  minimumSize: const Size(48, 44),
                                ),
                                onPressed: () {
                                  productProvider.setCategory('all');
                                  _scrollToProducts();
                                },
                                child: Text(
                                  productProvider.selectedCategoryId == 'all'
                                      ? s.browseAll
                                      : s.showAll,
                                  style: TextStyle(
                                    color: activeAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        CategoryChips(
                          onCategorySelected: _scrollToProducts,
                        ),

                        const SizedBox(height: 24),

                        // Featured / Popular Section
                        if (isLoading || featuredProducts.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  color: AppColors.forSuccess(isDark: isDark),
                                  size: 22,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    s.featuredAndTrending,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.sectionHeading(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (isLoading)
                            ProductHorizontalSkeleton(height: carouselHeight)
                          else
                            SizedBox(
                              height: carouselHeight,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: featuredProducts.length,
                                separatorBuilder: (_, __) => const SizedBox(width: 14),
                                itemBuilder: (context, index) {
                                  return SizedBox(
                                    width: 180,
                                    child: ProductCard(
                                      product: featuredProducts[index],
                                      heroTag: 'featured_${featuredProducts[index].id}',
                                    ),
                                  );
                                },
                              ),
                            ),
                          const SizedBox(height: 24),
                        ],

                        // All / Filtered Products Section
                        Padding(
                          key: _productsSectionKey,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  productProvider.selectedCategoryId == 'all'
                                      ? s.allProducts
                                      : productProvider.categories
                                          .where((c) => c.id == productProvider.selectedCategoryId)
                                          .map((c) => s.categoryName(c))
                                          .firstOrNull ??
                                          s.products,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.sectionHeading(context),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkElevated
                                      : AppColors.lightDivider,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  isLoading
                                      ? s.loading
                                      : s.itemCountLabel(filteredProducts.length),
                                  style: AppTypography.badge(
                                    color: isDark
                                        ? AppColors.goldLight
                                        : AppColors.primary,
                                    fontSize: 12,
                                    letterSpacing: 0.1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),

                // Virtualized Product Grid or Skeleton Loader
                if (isLoading)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      16.0 + horizontalInset,
                      0,
                      16.0 + horizontalInset,
                      110.0,
                    ),
                    sliver: ProductGridSkeletonSliver(
                      availableWidth: contentWidth,
                    ),
                  )
                else if (filteredProducts.isEmpty)
                  SliverPadding(
                    padding: EdgeInsets.only(
                      left: horizontalInset,
                      right: horizontalInset,
                      bottom: 110.0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: EmptyStateWidget(
                        icon: Icons.inventory_2_outlined,
                        title: s.noMatchingProducts,
                        subtitle: s.noMatchingProductsSubtitle,
                        buttonText: s.resetFilters,
                        buttonIcon: Icons.filter_alt_off_outlined,
                        onButtonPressed: () {
                          productProvider.resetFilters();
                        },
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      16.0 + horizontalInset,
                      0,
                      16.0 + horizontalInset,
                      110.0,
                    ),
                    sliver: SliverGrid(
                      gridDelegate: AppLayout.productGridDelegate(
                        contentWidth,
                        textScaler: MediaQuery.textScalerOf(context),
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return ProductCard(
                            product: filteredProducts[index],
                            heroTag: 'home_grid_${filteredProducts[index].id}',
                          );
                        },
                        childCount: filteredProducts.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HomeNotificationItem {
  final String title;
  final String body;
  final String timeLabel;
  final bool isRead;

  const _HomeNotificationItem({
    required this.title,
    required this.body,
    required this.timeLabel,
    this.isRead = false,
  });

  _HomeNotificationItem copyWith({bool? isRead}) {
    return _HomeNotificationItem(
      title: title,
      body: body,
      timeLabel: timeLabel,
      isRead: isRead ?? this.isRead,
    );
  }
}
