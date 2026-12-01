import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_layout.dart';
import '../../constants/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/gebeya_logo.dart';
import '../../widgets/product_card.dart';
import '../explore/explore_screen.dart';
import 'widgets/category_chips.dart';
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
    final productProvider = context.watch<ProductProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final featuredProducts = productProvider.featuredProducts;
    final filteredProducts = productProvider.filteredProducts;
    final firstName = user?.fullName.trim().split(RegExp(r'\s+')).firstOrNull;
    final greetingText = user == null
        ? 'Hello, Welcome to Gebeya'
        : (firstName != null && firstName.isNotEmpty
            ? 'Welcome back, $firstName'
            : 'Welcome back');

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 16,
        title: Row(
          children: [
            const GebeyaLogo(
              size: 44,
              borderRadius: 11,
              showWordmark: true,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                greetingText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.listTitle(
                  context,
                  fontWeight: FontWeight.w700,
                ).copyWith(height: 1.22),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: true,
              smallSize: 8,
              backgroundColor: isDark ? AppColors.gold : AppColors.goldOnLight,
              child: const Icon(Icons.notifications_none_rounded),
            ),
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications right now.'),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(milliseconds: 1400),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: isDark ? AppColors.gold : AppColors.primary,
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
                        const SizedBox(height: 12),

              // Search affordance
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ExploreScreen()),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          color: isDark ? AppColors.gold : AppColors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Search coffee, electronics, Habesha wear...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodyCompact(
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

              const SizedBox(height: 14),

              // Hero Promotional Carousel
              HeroBanner(
                onSelectCategory: (catId) {
                  productProvider.setCategory(catId);
                  _scrollToProducts();
                },
              ),

              const SizedBox(height: 12),

              // Categories Header & Chips
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Categories',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.sectionHeading(context),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: const Size(48, 32),
                      ),
                      onPressed: () {
                        productProvider.setCategory('all');
                        _scrollToProducts();
                      },
                      child: Text(
                        'View All',
                        style: TextStyle(
                          color: isDark ? AppColors.gold : AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              CategoryChips(
                onCategorySelected: _scrollToProducts,
              ),

              const SizedBox(height: 20),

              // Featured / Popular Section
              if (featuredProducts.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              color: AppColors.forSuccess(isDark: isDark),
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Featured & Trending',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.sectionHeading(context),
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
                          color: isDark
                              ? AppColors.gold.withValues(alpha: 0.14)
                              : AppColors.gold.withValues(alpha: 0.30),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? AppColors.gold.withValues(alpha: 0.38)
                                : AppColors.goldOnLight.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          'Hot Deals',
                          style: AppTypography.badge(
                            color: isDark ? AppColors.gold : AppColors.onGold,
                            fontSize: 12,
                            letterSpacing: 0.15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 280 +
                      AppLayout.textScaleExtraHeight(
                        MediaQuery.textScalerOf(context),
                      ),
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
                const SizedBox(height: 28),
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
                            ? 'Explore All Products'
                            : productProvider.categories
                                .where((c) => c.id == productProvider.selectedCategoryId)
                                .map((c) => c.name)
                                .firstOrNull ??
                                'Selected Category',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.sectionHeading(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkElevated
                            : AppColors.lightDivider,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${filteredProducts.length} items',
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
              const SizedBox(height: 14),
                  ],
                ),
              ),
            ),

            // Virtualized Product Grid
            if (filteredProducts.isEmpty)
              SliverPadding(
                padding: EdgeInsets.only(
                  left: horizontalInset,
                  right: horizontalInset,
                  bottom: 110.0,
                ),
                sliver: SliverToBoxAdapter(
                  child: EmptyStateWidget(
                    icon: Icons.inventory_2_outlined,
                    title: 'No products in this category',
                    subtitle:
                        'There are no items listed here yet. View all products or pick another category.',
                    buttonText: 'View All Products',
                    onButtonPressed: () {
                      productProvider.setCategory('all');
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
