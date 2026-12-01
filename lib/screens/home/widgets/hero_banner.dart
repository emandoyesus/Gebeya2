import 'dart:async';
import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_typography.dart';
import '../../../widgets/app_image.dart';

class HeroBannerItem {
  final String title;
  final String subtitle;
  final String ctaText;
  final String tag;
  final List<Color> gradient;
  final IconData icon;
  final String imageUrl;

  const HeroBannerItem({
    required this.title,
    required this.subtitle,
    required this.ctaText,
    required this.tag,
    required this.gradient,
    required this.icon,
    required this.imageUrl,
  });
}

class HeroBanner extends StatefulWidget {
  final Function(String categoryId)? onSelectCategory;

  const HeroBanner({super.key, this.onSelectCategory});

  @override
  State<HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<HeroBanner> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  final List<HeroBannerItem> _banners = const [
    HeroBannerItem(
      title: 'Welcome to Gebeya',
      subtitle: 'Curated Ethiopian heritage goods and everyday essentials, delivered in Addis Ababa.',
      ctaText: 'Shop New Arrivals',
      tag: 'NEW ARRIVALS',
      gradient: [Color(0xFF071410), Color(0xFF102A22), Color(0xFF050E0B)],
      icon: Icons.storefront_rounded,
      imageUrl: 'https://images.unsplash.com/photo-1472851294608-062f824d29cc?auto=format&fit=crop&w=1200&q=80',
    ),
    HeroBannerItem(
      title: 'Ethiopian Specialty Coffee',
      subtitle: 'Direct from Yirgacheffe & Sidama highlands. Freshly roasted.',
      ctaText: 'Shop Coffee Collection',
      tag: 'UP TO 20% OFF',
      gradient: [Color(0xFF1B0F0A), Color(0xFF341C12), Color(0xFF120A07)],
      icon: Icons.coffee_rounded,
      imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=1200&q=80',
    ),
    HeroBannerItem(
      title: 'Audio & Everyday Tech',
      subtitle: 'Noise-cancelling headphones, mechanical keyboards, and smart wearables.',
      ctaText: 'Shop Tech Deals',
      tag: 'TECH FLASH SALE',
      gradient: [Color(0xFF07131E), Color(0xFF0F293D), Color(0xFF050D15)],
      icon: Icons.headphones_rounded,
      imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=1200&q=80',
    ),
    HeroBannerItem(
      title: 'Smartphones & EV Gear',
      subtitle: 'iPhone 15 Pro, Galaxy S24 Ultra, portable chargers & auto gear.',
      ctaText: 'Explore Bestsellers',
      tag: 'BESTSELLERS',
      gradient: [Color(0xFF101226), Color(0xFF1C2244), Color(0xFF090B17)],
      icon: Icons.phone_android_rounded,
      imageUrl: 'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?auto=format&fit=crop&w=1200&q=80',
    ),
  ];

  void _handleBannerTap(int index) {
    if (widget.onSelectCategory == null) return;
    if (index == 0) {
      widget.onSelectCategory!('all');
    } else if (index == 1) {
      widget.onSelectCategory!('ethiopian_heritage');
    } else if (index == 2) {
      widget.onSelectCategory!('electronics');
    } else if (index == 3) {
      widget.onSelectCategory!('phones');
    }
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted &&
          TickerMode.of(context) &&
          !MediaQuery.disableAnimationsOf(context) &&
          _pageController.hasClients) {
        final nextPage = (_currentPage + 1) % _banners.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isWide = screenWidth >= 720;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.8);
    final bannerHeight = (isWide ? 225.0 : 185.0) + (textScale - 1.0) * 56.0;

    return Column(
      children: [
        SizedBox(
          height: bannerHeight,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: _banners.length,
            itemBuilder: (context, index) {
              final banner = _banners[index];
              return Semantics(
                button: true,
                label:
                    '${banner.tag}: ${banner.title}. ${banner.subtitle} ${banner.ctaText}',
                child: InkWell(
                  onTap: () => _handleBannerTap(index),
                  borderRadius: BorderRadius.circular(20),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.primary.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Background photography
                        AppImage(
                          imageUrl: banner.imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),

                        // Deep atmospheric overlay over photo
                        Container(
                          color: banner.gradient.last.withValues(alpha: 0.56),
                        ),

                        // High-contrast directional gradient scrim behind text
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                banner.gradient.first.withValues(alpha: 0.96),
                                banner.gradient[1].withValues(alpha: 0.88),
                                banner.gradient[1].withValues(alpha: 0.52),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.50, 0.78, 1.0],
                            ),
                          ),
                        ),

                        // Subtle diagonal color wash
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                banner.gradient.first.withValues(alpha: 0.35),
                                Colors.transparent,
                                banner.gradient[1].withValues(alpha: 0.35),
                              ],
                            ),
                          ),
                        ),

                        // Content layout
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.gold,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.gold.withValues(alpha: 0.25),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  banner.tag,
                                  style: AppTypography.badge(
                                    color: AppColors.onGold,
                                    fontSize: 11,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    banner.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.heroTitle(isWide: isWide),
                                  ),
                                  const SizedBox(height: 4),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 520),
                                    child: Text(
                                      banner.subtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.heroSubtitle(isWide: isWide),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      banner.ctaText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.badge(
                                        color: AppColors.gold,
                                        fontSize: 12.5,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: AppColors.gold,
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
            },
          ),
        ),
        const SizedBox(height: 4),
        // Indicators
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_banners.length, (index) {
              final isCurrent = index == _currentPage;
              return Semantics(
                button: true,
                selected: isCurrent,
                label: 'Slide ${index + 1} of ${_banners.length}: ${_banners[index].title}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    if (!_pageController.hasClients) return;
                    if (disableAnimations) {
                      _pageController.jumpToPage(index);
                    } else {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 28),
                    child: Center(
                      child: AnimatedContainer(
                        duration: disableAnimations
                            ? Duration.zero
                            : const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isCurrent ? 24 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? (isDark ? AppColors.gold : AppColors.primary)
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightTextMuted.withValues(alpha: 0.4)),
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: isCurrent && isDark
                              ? [
                                  BoxShadow(
                                    color: AppColors.gold.withValues(alpha: 0.35),
                                    blurRadius: 6,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
