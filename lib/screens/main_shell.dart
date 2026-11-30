import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_layout.dart';
import '../constants/app_typography.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import 'cart/cart_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';
import 'wishlist/wishlist_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0; // Default to Home
  final Set<int> _visitedTabs = {0};

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
      _visitedTabs.add(index);
    });
  }

  Widget _buildBadge({
    required int count,
    required Color backgroundColor,
    required Color textColor,
    required IconData icon,
  }) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text(
        '$count',
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 10,
          fontFeatures: AppTypography.tabularFeatures,
        ),
      ),
      backgroundColor: backgroundColor,
      textColor: textColor,
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cartCount = context.watch<CartProvider>().itemCount;
    final wishlistCount = context.watch<WishlistProvider>().count;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final useRail = screenWidth >= AppLayout.railBreakpoint;
    final extendRail = screenWidth >= AppLayout.extendedRailBreakpoint;
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;
    final onActiveAccent = isDark ? AppColors.onGold : AppColors.goldLight;
    final mutedColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final tabStack = IndexedStack(
      index: _currentIndex,
      children: List.generate(4, (index) {
        if (!_visitedTabs.contains(index)) {
          return const SizedBox.shrink();
        }
        final Widget tab = switch (index) {
          0 => HomeScreen(onNavigateTab: _onTabSelected),
          1 => CartScreen(onNavigateTab: _onTabSelected),
          2 => WishlistScreen(onNavigateTab: _onTabSelected),
          _ => ProfileScreen(onNavigateTab: _onTabSelected),
        };
        return TickerMode(
          enabled: _currentIndex == index,
          child: HeroMode(
            enabled: _currentIndex == index,
            child: tab,
          ),
        );
      }),
    );

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: _onTabSelected,
              extended: extendRail,
              minWidth: 76,
              minExtendedWidth: 204,
              backgroundColor:
                  isDark ? AppColors.darkSurface : AppColors.lightSurface,
              labelType: extendRail
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              indicatorColor:
                  activeAccent.withValues(alpha: isDark ? 0.18 : 0.12),
              selectedIconTheme: IconThemeData(color: activeAccent),
              unselectedIconTheme: IconThemeData(color: mutedColor),
              selectedLabelTextStyle: TextStyle(
                color: activeAccent,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              unselectedLabelTextStyle: TextStyle(
                color: mutedColor,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              leading: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: extendRail ? 16 : 8,
                ),
                child: extendRail
                    ? Row(
                        children: [
                          Text(
                            'Gebeya',
                            style: AppTypography.brandWordmark(isDark: isDark),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: BorderRadius.circular(6),
                              border: isDark
                                  ? null
                                  : Border.all(
                                      color: AppColors.goldOnLight
                                          .withValues(alpha: 0.45),
                                      width: 1,
                                    ),
                            ),
                            child: const Text(
                              'ገበያ',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.onGold,
                                fontFamilyFallback:
                                    AppTypography.ethiopicFallbacks,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'ገበያ',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onGold,
                            fontFamilyFallback:
                                AppTypography.ethiopicFallbacks,
                          ),
                        ),
                      ),
              ),
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: _buildBadge(
                    count: cartCount,
                    backgroundColor: activeAccent,
                    textColor: onActiveAccent,
                    icon: Icons.shopping_bag_outlined,
                  ),
                  selectedIcon: _buildBadge(
                    count: cartCount,
                    backgroundColor: activeAccent,
                    textColor: onActiveAccent,
                    icon: Icons.shopping_bag_rounded,
                  ),
                  label: const Text('Cart'),
                ),
                NavigationRailDestination(
                  icon: _buildBadge(
                    count: wishlistCount,
                    backgroundColor: AppColors.error,
                    textColor: Colors.white,
                    icon: Icons.favorite_border_rounded,
                  ),
                  selectedIcon: _buildBadge(
                    count: wishlistCount,
                    backgroundColor: AppColors.error,
                    textColor: Colors.white,
                    icon: Icons.favorite_rounded,
                  ),
                  label: const Text('Wishlist'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text('Profile'),
                ),
              ],
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            Expanded(child: tabStack),
          ],
        ),
      );
    }

    return Scaffold(
      body: tabStack,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 1.2,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF030806).withValues(alpha: isDark ? 0.55 : 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: _onTabSelected,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            letterSpacing: 0.1,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
            letterSpacing: 0.1,
          ),
          selectedItemColor: activeAccent,
          unselectedItemColor: mutedColor,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: _buildBadge(
                count: cartCount,
                backgroundColor: activeAccent,
                textColor: onActiveAccent,
                icon: Icons.shopping_bag_outlined,
              ),
              activeIcon: _buildBadge(
                count: cartCount,
                backgroundColor: activeAccent,
                textColor: onActiveAccent,
                icon: Icons.shopping_bag_rounded,
              ),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: _buildBadge(
                count: wishlistCount,
                backgroundColor: AppColors.error,
                textColor: Colors.white,
                icon: Icons.favorite_border_rounded,
              ),
              activeIcon: _buildBadge(
                count: wishlistCount,
                backgroundColor: AppColors.error,
                textColor: Colors.white,
                icon: Icons.favorite_rounded,
              ),
              label: 'Wishlist',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
