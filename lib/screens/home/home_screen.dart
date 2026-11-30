import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_layout.dart';
import '../../constants/app_typography.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/product_card.dart';
import '../checkout/widgets/delivery_pin_picker_modal.dart';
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
  String _guestSubcity = 'Bole';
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

  void _openLocationPicker(BuildContext context, UserModel? user) {
    final currentSubcity = user?.defaultSubcity ?? _guestSubcity;
    DeliveryPinPickerModal.show(
      context: context,
      initialSubcity: currentSubcity,
      onLocationSelected: (point) {
        setState(() {
          _guestSubcity = point.subcity;
        });
        if (user != null) {
          context.read<AuthProvider>().updateProfile(
            defaultSubcity: point.subcity,
            defaultStreet: point.landmark,
          );
        }
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Delivery location updated to ${point.subcity} (${point.landmark}).',
            ),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(milliseconds: 2000),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final productProvider = context.watch<ProductProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final featuredProducts = productProvider.featuredProducts;
    final filteredProducts = productProvider.filteredProducts;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Gebeya',
                  style: AppTypography.brandWordmark(isDark: isDark),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(6),
                    border: isDark
                        ? null
                        : Border.all(
                            color: AppColors.goldOnLight.withValues(alpha: 0.45),
                            width: 1,
                          ),
                  ),
                  child: const Text(
                    'ገበያ',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onGold,
                      fontFamilyFallback: AppTypography.ethiopicFallbacks,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            InkWell(
              onTap: () => _openLocationPicker(context, user),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 14,
                      color: isDark ? AppColors.gold : AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        user != null
                            ? 'Deliver to ${user.defaultCity}, ${user.defaultSubcity}'
                            : 'Deliver to Addis Ababa, $_guestSubcity',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: isDark ? AppColors.gold : AppColors.primary,
                    ),
                  ],
                ),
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
                      color: isDark ? AppColors.darkCard : Colors.white,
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
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Hero Promotional Carousel
              HeroBanner(
                onSelectCategory: (catId) {
                  productProvider.setCategory(catId);
                  _scrollToProducts();
                },
              ),

              const SizedBox(height: 22),

              // Categories Header & Chips
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Categories',
                      style: AppTypography.sectionHeading(context),
                    ),
                    TextButton(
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
              const SizedBox(height: 8),
              CategoryChips(
                onCategorySelected: _scrollToProducts,
              ),

              const SizedBox(height: 26),

              // Featured / Popular Section
              if (featuredProducts.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            color: isDark ? AppColors.flame : AppColors.flameOnLight,
                            size: 22,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Featured & Trending',
                            style: AppTypography.sectionHeading(context),
                          ),
                        ],
                      ),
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
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.gold : AppColors.onGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 280,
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
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFeatures: AppTypography.tabularFeatures,
                          color: isDark
                              ? AppColors.goldLight
                              : AppColors.primary,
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
                  gridDelegate: AppLayout.productGridDelegate(contentWidth),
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
