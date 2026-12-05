import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_layout.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_typography.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/app_image.dart';
import '../../widgets/empty_state_widget.dart';
import '../checkout/checkout_screen.dart';
import '../details/product_detail_screen.dart';

class CartScreen extends StatefulWidget {
  final Function(int tabIndex)? onNavigateTab;

  const CartScreen({super.key, this.onNavigateTab});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _couponController = TextEditingController();
  final NumberFormat _currencyFormat = NumberFormat('#,##0.00');

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon(CartProvider cart) {
    final code = _couponController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a promo code first, such as GEBEYA10.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final success = cart.applyCoupon(code);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Promo code "$code" applied.',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.successOnLight,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _couponController.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Promo code not recognized. Try GEBEYA10 or WELCOME20.',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.errorOnLight,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = AppStrings.of(context);
    final cart = context.watch<CartProvider>();
    final items = cart.itemList;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Row(
          children: [
            Text(s.shoppingCart),
            if (cart.itemCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (isDark ? AppColors.primaryLight : AppColors.primary)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${cart.itemCount}',
                  style: AppTypography.badge(
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                    fontSize: 12,
                    letterSpacing: 0.0,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: s.clearCart,
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(s.clearCartTitle),
                    content: Text(s.clearCartConfirm(cart.itemCount)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(s.keepItems),
                      ),
                      TextButton(
                        onPressed: () {
                          cart.clearCart();
                          Navigator.pop(ctx);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.forError(isDark: isDark),
                        ),
                        child: Text(s.removeAll),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: items.isEmpty
          ? EmptyStateWidget(
              icon: Icons.shopping_bag_outlined,
              title: s.cartEmptyTitle,
              subtitle: s.cartEmptySubtitle,
              buttonText: s.startShopping,
              onButtonPressed: () {
                widget.onNavigateTab?.call(0); // Navigate to Home (index 0)
              },
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final isTwoPane = constraints.maxWidth >= AppLayout.twoPaneBreakpoint;
                if (isTwoPane) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: AdaptiveCenteredContainer(
                      maxWidth: AppLayout.maxSplitWidth,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 7,
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: items.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                return _buildCartItemCard(
                                  context,
                                  items[index],
                                  cart,
                                  isDark,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 5,
                            child: Column(
                              children: [
                                _buildPromoSection(context, cart, isDark),
                                const SizedBox(height: 16),
                                _buildCheckoutBar(
                                  context,
                                  cart,
                                  isDark,
                                  asCard: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length + 1, // items + promo code section
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          if (index < items.length) {
                            final item = items[index];
                            return _buildCartItemCard(context, item, cart, isDark);
                          }
                          return _buildPromoSection(context, cart, isDark);
                        },
                      ),
                    ),
                    _buildCheckoutBar(context, cart, isDark),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildCartItemCard(
    BuildContext context,
    dynamic item,
    CartProvider cart,
    bool isDark,
  ) {
    final product = item.product;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final heroTag = 'cart_${item.cartItemId}';

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Material(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(
                  productId: product.id,
                  heroTag: heroTag,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: Hero(
                      tag: heroTag,
                      child: AppImage(
                        imageUrl: product.imageUrls.isNotEmpty
                            ? product.imageUrls.first
                            : '',
                        fit: BoxFit.cover,
                        cacheWidth: (80 * dpr).round(),
                      ),
                    ),
                  ),
                ),
          const SizedBox(width: 12),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.of(context).productName(product),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardTitle(context),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      tooltip: AppStrings.of(context).tr('Remove item', 'እቃ አስወግድ'),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      onPressed: () => cart.removeItem(item.cartItemId),
                    ),
                  ],
                ),
                if (item.selectedColor != null || item.selectedSize != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (item.selectedColor != null) item.selectedColor,
                      if (item.selectedSize != null) item.selectedSize,
                    ].join(' • '),
                    style: AppTypography.metadata(context),
                  ),
                ],
                const SizedBox(height: 8),

                // Price & Stepper
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${_currencyFormat.format(item.totalPrice)} ETB',
                          style: AppTypography.price(
                            context,
                            fontSize: 15,
                            color: isDark ? AppColors.primaryLight : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            button: true,
                            label: 'Decrease quantity',
                            child: InkWell(
                              onTap: () => cart.decreaseQuantity(item.cartItemId),
                              borderRadius: BorderRadius.circular(8),
                              child: const SizedBox(
                                width: 48,
                                height: 48,
                                child: Center(child: Icon(Icons.remove, size: 16)),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: AnimatedSwitcher(
                              duration: disableAnimations
                                  ? Duration.zero
                                  : const Duration(milliseconds: 180),
                              transitionBuilder: (child, animation) {
                                return ScaleTransition(scale: animation, child: child);
                              },
                              child: Text(
                                '${item.quantity}',
                                key: ValueKey<int>(item.quantity),
                                style: AppTypography.tabular(
                                  AppTypography.cardTitle(
                                    context,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: 'Increase quantity',
                            child: InkWell(
                              onTap: () => cart.increaseQuantity(item.cartItemId),
                              borderRadius: BorderRadius.circular(8),
                              child: const SizedBox(
                                width: 48,
                                height: 48,
                                child: Center(child: Icon(Icons.add, size: 16)),
                              ),
                            ),
                          ),
                        ],
                      ),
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
  }

  Widget _buildPromoSection(
    BuildContext context,
    CartProvider cart,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_offer_outlined,
                size: 18,
                color: isDark ? AppColors.accent : AppColors.goldOnLight,
              ),
              const SizedBox(width: 8),
              Text(
                AppStrings.of(context).havePromoCode,
                style: AppTypography.cardTitle(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (cart.couponCode != null) ...[
            Builder(
              builder: (context) {
                final successColor = AppColors.forSuccess(isDark: isDark);
                return Container(
                  padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4, right: 4),
                  decoration: BoxDecoration(
                    color: successColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: successColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: successColor,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Code "${cart.couponCode}" Applied',
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.cardTitle(
                                  context,
                                  fontSize: 13,
                                  color: successColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        tooltip: 'Remove promo code',
                        onPressed: () => cart.removeCoupon(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      ),
                    ],
                  ),
                );
              },
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _couponController,
                    maxLength: 20,
                    buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: AppStrings.of(context).promoCodeLabel,
                      hintText: 'e.g. GEBEYA10',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => _applyCoupon(cart),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  ),
                  child: Text(AppStrings.of(context).applyCode),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCheckoutBar(
    BuildContext context,
    CartProvider cart,
    bool isDark, {
    bool asCard = false,
  }) {
    final s = AppStrings.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: asCard
          ? BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            )
          : BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Cost breakdown
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    s.subtotal,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyCompact(context, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${_currencyFormat.format(cart.subtotal)} ETB',
                      style: AppTypography.tabular(
                        AppTypography.cardTitle(
                          context,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (cart.discountAmount > 0) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      s.discount,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyCompact(
                        context,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.forSuccess(isDark: isDark),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '-${_currencyFormat.format(cart.discountAmount)} ETB',
                        style: AppTypography.price(
                          context,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forSuccess(isDark: isDark),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    s.deliveryFee,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyCompact(context, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      cart.shippingFee == 0
                          ? s.free
                          : '${_currencyFormat.format(cart.shippingFee)} ETB',
                      style: AppTypography.tabular(
                        AppTypography.cardTitle(
                          context,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: cart.shippingFee == 0
                              ? AppColors.forSuccess(isDark: isDark)
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    s.vat15,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyCompact(context, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${_currencyFormat.format(cart.taxAmount)} ETB',
                      style: AppTypography.tabular(
                        AppTypography.cardTitle(
                          context,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    s.totalToPay,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.listTitle(
                      context,
                      fontWeight: FontWeight.w800,
                    ).copyWith(fontSize: 16),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${_currencyFormat.format(cart.grandTotal)} ETB',
                      style: AppTypography.price(
                        context,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: isDark ? AppColors.primaryLight : AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Checkout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CheckoutScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.lock_outline_rounded, size: 18),
                label: Text(
                  s.proceedToCheckout(cart.itemCount),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
