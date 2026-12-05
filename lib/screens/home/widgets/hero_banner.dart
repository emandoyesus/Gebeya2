import 'dart:async';
import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_strings.dart';
import '../../../constants/app_typography.dart';
import '../../../widgets/app_image.dart';

class HeroBannerItem {
  final String title;
  final String titleAm;
  final String subtitle;
  final String subtitleAm;
  final String ctaText;
  final String ctaTextAm;
  final String tag;
  final String tagAm;
  final Color backdropColor;
  final IconData icon;
  final String imageUrl;

  const HeroBannerItem({
    required this.title,
    required this.titleAm,
    required this.subtitle,
    required this.subtitleAm,
    required this.ctaText,
    required this.ctaTextAm,
    required this.tag,
    required this.tagAm,
    required this.backdropColor,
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
  DateTime? _pauseAutoAdvanceUntil;

  final List<HeroBannerItem> _banners = const [
    HeroBannerItem(
      title: 'Welcome to Gebeya',
      titleAm: 'ወደ ገበያ እንኳን በደህና መጡ',
      subtitle: 'Curated Ethiopian heritage goods and everyday essentials, delivered in Addis Ababa.',
      subtitleAm: 'ተመራጭ የኢትዮጵያ ባህላዊ ምርቶች እና የዕለት ተዕለት እቃዎች አዲስ አበባ ውስጥ ይደርሳሉ።',
      ctaText: 'Shop New Arrivals',
      ctaTextAm: 'አዲስ የመጡትን ይግዙ',
      tag: 'NEW ARRIVALS',
      tagAm: 'አዲስ የመጡ',
      backdropColor: Color(0xFF071410),
      icon: Icons.storefront_rounded,
      imageUrl: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?auto=format&fit=crop&w=1200&q=80',
    ),
    HeroBannerItem(
      title: 'Ethiopian Specialty Coffee',
      titleAm: 'የኢትዮጵያ ስፔሻሊቲ ቡና',
      subtitle: 'Direct from Yirgacheffe & Sidama highlands. Freshly roasted.',
      subtitleAm: 'በቀጥታ ከይርጋጨፌ እና ሲዳማ ደጋማ ቦታዎች። ትኩስ የተቆላ።',
      ctaText: 'Shop Coffee Collection',
      ctaTextAm: 'የቡና ስብስብ ይግዙ',
      tag: 'UP TO 20% OFF',
      tagAm: 'እስከ 20% ቅናሽ',
      backdropColor: Color(0xFF1B0F0A),
      icon: Icons.coffee_rounded,
      imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=1200&q=80',
    ),
    HeroBannerItem(
      title: 'Audio & Everyday Tech',
      titleAm: 'ኦዲዮ እና የዕለት ቴክኖሎጂ',
      subtitle: 'Noise-cancelling headphones, mechanical keyboards, and smart wearables.',
      subtitleAm: 'ድምጽ የሚከላከሉ ሄድፎኖች፣ መካኒካል ኪቦርዶች እና ስማርት ሰዓቶች።',
      ctaText: 'Shop Tech Deals',
      ctaTextAm: 'የቴክ ቅናሾችን ይግዙ',
      tag: 'TECH FLASH SALE',
      tagAm: 'የቴክ ቅናሽ',
      backdropColor: Color(0xFF07131E),
      icon: Icons.headphones_rounded,
      imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=1200&q=80',
    ),
    HeroBannerItem(
      title: 'Smartphones & EV Gear',
      titleAm: 'ስማርት ስልኮች እና የመኪና እቃዎች',
      subtitle: 'iPhone 15 Pro, Galaxy S24 Ultra, portable chargers & auto gear.',
      subtitleAm: 'አይፎን 15 ፕሮ፣ ጋላክሲ ኤስ24 አልትራ፣ ቻርጀሮች እና የመኪና እቃዎች።',
      ctaText: 'Explore Bestsellers',
      ctaTextAm: 'ተወዳጅ ምርቶችን ይመልከቱ',
      tag: 'BESTSELLERS',
      tagAm: 'በብዛት የተሸጡ',
      backdropColor: Color(0xFF101226),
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

  void _pauseAutoAdvance() {
    _pauseAutoAdvanceUntil = DateTime.now().add(const Duration(seconds: 12));
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pauseAutoAdvanceUntil != null &&
          DateTime.now().isBefore(_pauseAutoAdvanceUntil!)) {
        return;
      }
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
    final s = AppStrings.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isWide = screenWidth >= 720;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.8);
    final bannerHeight = (isWide ? 225.0 : 185.0) + (textScale - 1.0) * 56.0;
    final bannerCacheWidth = ((screenWidth - 32).clamp(320.0, 1280.0) * dpr).round();

    return Column(
      children: [
        SizedBox(
          height: bannerHeight,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollStartNotification &&
                  notification.dragDetails != null) {
                _pauseAutoAdvance();
              }
              return false;
            },
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemCount: _banners.length,
              itemBuilder: (context, index) {
              final banner = _banners[index];
              final tag = s.tr(banner.tag, banner.tagAm);
              final title = s.tr(banner.title, banner.titleAm);
              final subtitle = s.tr(banner.subtitle, banner.subtitleAm);
              final ctaText = s.tr(banner.ctaText, banner.ctaTextAm);
              final borderColor = isDark
                  ? AppColors.darkBorder
                  : AppColors.primary.withValues(alpha: 0.25);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Semantics(
                  button: true,
                  label: '$tag: $title. $subtitle $ctaText',
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor, width: 1),
                    ),
                    child: Material(
                      color: banner.backdropColor,
                      borderRadius: BorderRadius.circular(20),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _handleBannerTap(index),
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
                            cacheWidth: bannerCacheWidth,
                          ),

                          // Solid high-contrast flat scrim behind text
                          Container(
                            color: banner.backdropColor.withValues(alpha: 0.78),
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
                                  ),
                                  child: Text(
                                    tag,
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
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.heroTitle(isWide: isWide),
                                    ),
                                    const SizedBox(height: 4),
                                    ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxWidth: 520),
                                      child: Text(
                                        subtitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.heroSubtitle(
                                            isWide: isWide),
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        ctaText,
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
                ),
              );
            },
          ),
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
                    _pauseAutoAdvance();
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
