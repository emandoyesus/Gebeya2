import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'skeleton_loaders.dart';

class AppImage extends StatelessWidget {
  @visibleForTesting
  static bool bypassDiskCacheForTest = false;

  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final int? cacheWidth;
  final int? cacheHeight;

  const AppImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.cacheWidth,
    this.cacheHeight,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor = isDark ? AppColors.darkCard : AppColors.lightDivider;
    final mutedIconColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final int? resolvedCacheWidth = cacheWidth ??
        (cacheHeight == null && width != null && width!.isFinite
            ? (width! * dpr).round()
            : null);
    final int? resolvedCacheHeight = cacheHeight ??
        (resolvedCacheWidth == null && height != null && height!.isFinite
            ? (height! * dpr).round()
            : null);
    final int maxDiskWidth = resolvedCacheWidth != null
        ? resolvedCacheWidth.clamp(240, 1200)
        : 1000;

    if (imageUrl.isEmpty) {
      return Container(
        width: width ?? double.infinity,
        height: height ?? double.infinity,
        color: placeholderColor,
        child: Icon(Icons.shopping_bag_outlined, color: mutedIconColor),
      );
    }

    Widget buildErrorFallback() {
      return Container(
        width: width ?? double.infinity,
        height: height ?? double.infinity,
        color: placeholderColor,
        child: Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: mutedIconColor,
            size: 24,
          ),
        ),
      );
    }

    if (bypassDiskCacheForTest) {
      return SizedBox(
        width: width ?? double.infinity,
        height: height ?? double.infinity,
        child: Image.network(
          imageUrl,
          width: width ?? double.infinity,
          height: height ?? double.infinity,
          fit: fit,
          cacheWidth: resolvedCacheWidth,
          cacheHeight: resolvedCacheHeight,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || frame != null) {
              return SizedBox.expand(child: child);
            }
            return SkeletonBox(
              key: const ValueKey('image_placeholder'),
              width: width ?? double.infinity,
              height: height ?? double.infinity,
              borderRadius: BorderRadius.zero,
            );
          },
          errorBuilder: (context, error, stackTrace) => buildErrorFallback(),
        ),
      );
    }

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width ?? double.infinity,
        height: height ?? double.infinity,
        fit: fit,
        memCacheWidth: resolvedCacheWidth,
        memCacheHeight: resolvedCacheHeight,
        maxWidthDiskCache: maxDiskWidth,
        fadeInDuration:
            disableAnimations ? Duration.zero : const Duration(milliseconds: 200),
        fadeOutDuration:
            disableAnimations ? Duration.zero : const Duration(milliseconds: 120),
        placeholder: (context, url) => SkeletonBox(
          key: const ValueKey('image_placeholder'),
          width: width ?? double.infinity,
          height: height ?? double.infinity,
          borderRadius: BorderRadius.zero,
        ),
        errorWidget: (context, url, error) => buildErrorFallback(),
      ),
    );
  }
}
