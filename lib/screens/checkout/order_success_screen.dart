import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_layout.dart';
import '../../constants/app_typography.dart';
import '../../models/order.dart';
import '../profile/order_detail_screen.dart';
import '../profile/widgets/digital_tax_receipt_dialog.dart';

class OrderSuccessScreen extends StatelessWidget {
  final OrderModel order;

  const OrderSuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final successColor = AppColors.forSuccess(isDark: isDark);
    final currencyFormat = NumberFormat('#,##0.00');
    final dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24),
            child: AdaptiveCenteredContainer(
              maxWidth: AppLayout.maxSuccessWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),

                  // Animated celebration icon (honors Reduce Motion)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: disableAnimations ? 1.0 : 0.6, end: 1.0),
                    duration: disableAnimations
                        ? Duration.zero
                        : const Duration(milliseconds: 600),
                    curve: disableAnimations ? Curves.linear : Curves.elasticOut,
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: child,
                      );
                    },
                    child: Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        color: successColor.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: successColor.withValues(alpha: 0.28),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: successColor.withValues(alpha: 0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 64,
                          color: successColor,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),

                // Success Title
                Text(
                  'Order Placed Successfully!',
                  textAlign: TextAlign.center,
                  style: AppTypography.displayTitle(context),
                ),
                const SizedBox(height: 8),
                Text(
                  'እናመሰግናለን! Thank you for shopping with Gebeya.',
                  textAlign: TextAlign.center,
                  style: AppTypography.amharicSubtitle(
                    context,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),

                // Order Summary Receipt Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order Number',
                            style: AppTypography.bodyCompact(context, fontSize: 13),
                          ),
                          Text(
                            '#${order.id}',
                            style: AppTypography.tabular(
                              AppTypography.cardTitle(
                                context,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Payment Method',
                            style: AppTypography.bodyCompact(context, fontSize: 13),
                          ),
                          Text(
                            order.paymentMethodDisplay,
                            style: AppTypography.cardTitle(
                              context,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Date & Time',
                            style: AppTypography.bodyCompact(context, fontSize: 13),
                          ),
                          Text(
                            dateFormat.format(order.createdAt),
                            style: AppTypography.metadata(
                              context,
                              tabular: true,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Paid',
                            style: AppTypography.listTitle(
                              context,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${currencyFormat.format(order.total)} ETB',
                            style: AppTypography.price(
                              context,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: isDark
                                  ? AppColors.primaryLight
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Actions
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => DigitalTaxReceiptDialog.show(context, order),
                    icon: const Icon(Icons.receipt_long_rounded, size: 18),
                    label: const Text('View & Share Tax Invoice'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderDetailScreen(order: order),
                        ),
                      );
                    },
                    icon: const Icon(Icons.local_shipping_outlined, size: 18),
                    label: const Text('Track Order'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: const Text('Continue Shopping'),
                  ),
                ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  }
}
