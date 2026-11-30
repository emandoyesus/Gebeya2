import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_layout.dart';
import '../../constants/app_typography.dart';
import '../../models/order.dart';
import '../../models/shipping_address.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../services/api_service.dart';
import 'order_success_screen.dart';
import 'widgets/delivery_pin_picker_modal.dart';
import 'widgets/payment_transfer_dialog.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _streetController;
  late TextEditingController _cityController;

  String _selectedSubcity = 'Bole';
  final List<String> _subcities = [
    'Bole',
    'Kazanchis',
    'Kirkos',
    'Lideta',
    'Yeka',
    'Arada',
    'Gulele',
    'Akaki-Kality',
    'Nifas Silk-Lafto',
    'Kolfe Keranio',
  ];

  PaymentMethodType _selectedPaymentMethod = PaymentMethodType.telebirr;
  bool _isExpressDelivery = false;
  bool _isPlacingOrder = false;

  final NumberFormat _currencyFormat = NumberFormat('#,##0.00');

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _phoneController = TextEditingController(text: user?.phoneNumber ?? '+251 9');
    _streetController = TextEditingController(text: user?.defaultStreet ?? '');
    _cityController = TextEditingController(text: user?.defaultCity ?? 'Addis Ababa');
    if (user != null && _subcities.contains(user.defaultSubcity)) {
      _selectedSubcity = user.defaultSubcity;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _handlePlaceOrder() async {
    if (_isPlacingOrder) return;
    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<CartProvider>();
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your cart is empty. Add an item before checking out.'),
        ),
      );
      return;
    }

    final shippingFee = cart.shippingFee + (_isExpressDelivery ? 100.0 : 0.0);
    final total = (cart.subtotal - cart.discountAmount) +
        shippingFee +
        cart.taxAmount;

    final shippingAddress = ShippingAddress(
      fullName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      streetAddress: _streetController.text.trim(),
      city: _cityController.text.trim(),
      subcity: _selectedSubcity,
    );

    String? txnId;
    String? proofNote;

    // If Telebirr or CBE Birr is selected, display zero-cost direct transfer dialog
    if (_selectedPaymentMethod == PaymentMethodType.telebirr ||
        _selectedPaymentMethod == PaymentMethodType.cbeBirr) {
      final confirmed = await PaymentTransferDialog.show(
        context: context,
        method: _selectedPaymentMethod,
        amount: total,
        onConfirmed: (id, note) {
          txnId = id;
          proofNote = note;
        },
      );

      if (confirmed != true) return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      // Optional call to backend if live API is enabled
      final lineItems = cart.itemList
          .map((ci) => {
                'productId': ci.product.id,
                'name': ci.product.name,
                'quantity': ci.quantity,
                'price': ci.product.price,
                'selectedColor': ci.selectedColor,
                'selectedSize': ci.selectedSize,
              })
          .toList();

      await ApiService().createCheckoutSession(
        items: lineItems,
        customer: shippingAddress.toJson(),
        paymentMethod: _selectedPaymentMethod.name,
        total: total,
      );

      if (!mounted) return;

      final newOrder = await context.read<OrderProvider>().placeOrder(
            items: cart.itemList,
            subtotal: cart.subtotal,
            discount: cart.discountAmount,
            shippingFee: shippingFee,
            tax: cart.taxAmount,
            total: total,
            shippingAddress: shippingAddress,
            paymentMethod: _selectedPaymentMethod,
            paymentTransactionId: txnId,
            paymentProofNote: proofNote,
          );

      // Clear cart
      cart.clearCart();

      if (!mounted) return;
      setState(() => _isPlacingOrder = false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(order: newOrder),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPlacingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to complete your order. Please check your internet connection and try again.',
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;
    final cart = context.watch<CartProvider>();

    final extraExpressFee = _isExpressDelivery ? 100.0 : 0.0;
    final finalShipping = cart.shippingFee + extraExpressFee;
    final finalTotal =
        (cart.subtotal - cart.discountAmount) + finalShipping + cart.taxAmount;

    final isWide = MediaQuery.sizeOf(context).width >= AppLayout.checkoutTwoPaneBreakpoint;

    final leftSections = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Delivery Address Card
        _buildSectionHeader('1. Delivery Address', Icons.location_on_outlined),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Column(
            children: [
                    TextFormField(
                      controller: _nameController,
                      maxLength: 60,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                        counterText: '',
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Enter the recipient\'s full name';
                        }
                        if (val.trim().length < 3) {
                          return 'Name must be at least 3 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 20,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        hintText: '+251 91 123 4567',
                        prefixIcon: Icon(Icons.phone_outlined),
                        counterText: '',
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Enter a contact phone number for delivery updates';
                        }
                        final cleaned = val.replaceAll(RegExp(r'[\s\-\(\)]'), '');
                        if (cleaned.length < 9) {
                          return 'Enter a valid 9+ digit phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedSubcity,
                      decoration: const InputDecoration(
                        labelText: 'Subcity',
                        prefixIcon: Icon(Icons.map_outlined),
                      ),
                      items: _subcities.map((sc) {
                        return DropdownMenuItem(value: sc, child: Text(sc));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedSubcity = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _streetController,
                      maxLength: 140,
                      decoration: const InputDecoration(
                        labelText: 'Street Address & Landmark',
                        hintText: 'e.g. Near Medhanialem Church, Bole',
                        prefixIcon: Icon(Icons.home_outlined),
                        counterText: '',
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Enter a street name, building, or nearby landmark';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    // Visual GPS Pin Button
                    InkWell(
                      onTap: () {
                        DeliveryPinPickerModal.show(
                          context: context,
                          initialSubcity: _selectedSubcity,
                          onLocationSelected: (point) {
                            setState(() {
                              if (_subcities.contains(point.subcity)) {
                                _selectedSubcity = point.subcity;
                              }
                              _streetController.text = '${point.landmark} (${point.description})';
                            });
                          },
                        );
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: activeAccent.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: activeAccent.withValues(alpha: 0.30)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.pin_drop_rounded, size: 18, color: activeAccent),
                            const SizedBox(width: 8),
                            Text(
                              'Choose Landmark on Addis Ababa Map',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: activeAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 2. Delivery Options
              _buildSectionHeader('2. Delivery Speed', Icons.local_shipping_outlined),
              const SizedBox(height: 12),
              Material(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => setState(() => _isExpressDelivery = false),
                      child: RadioListTile<bool>(
                        value: false,
                        groupValue: _isExpressDelivery,
                        onChanged: (val) =>
                            setState(() => _isExpressDelivery = val ?? false),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        title: const Text(
                          'Standard Delivery (1-2 Days)',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        subtitle: Text(
                          cart.shippingFee == 0
                              ? 'Free Delivery (orders over 5,000 ETB)'
                              : '150.00 ETB flat rate',
                        ),
                        activeColor: activeAccent,
                      ),
                    ),
                    const Divider(height: 1),
                    InkWell(
                      onTap: () => setState(() => _isExpressDelivery = true),
                      child: RadioListTile<bool>(
                        value: true,
                        groupValue: _isExpressDelivery,
                        onChanged: (val) =>
                            setState(() => _isExpressDelivery = val ?? true),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        title: const Text(
                          'Same-Day Express Dispatch (Addis Ababa)',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        subtitle: const Text('Arrives today • +100.00 ETB'),
                        activeColor: activeAccent,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 3. Payment Method
              _buildSectionHeader('3. Payment Method', Icons.payment_outlined),
              const SizedBox(height: 12),
              Material(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _buildPaymentTile(
                      PaymentMethodType.telebirr,
                      'Telebirr (Ethio Telecom)',
                      'Transfer via Telebirr and enter your SMS reference',
                      Icons.phone_android_rounded,
                      AppColors.telebirr,
                      isDark,
                    ),
                    const Divider(height: 1),
                    _buildPaymentTile(
                      PaymentMethodType.cbeBirr,
                      'CBE Birr',
                      'Transfer via CBE Birr and enter your transaction reference',
                      Icons.account_balance_rounded,
                      AppColors.cbeBirr,
                      isDark,
                    ),
                    const Divider(height: 1),
                    _buildPaymentTile(
                      PaymentMethodType.chapa,
                      'Chapa Payment Gateway',
                      'Cards, Ethiopian bank transfers & digital wallets',
                      Icons.bolt_rounded,
                      AppColors.chapa,
                      isDark,
                    ),
                    const Divider(height: 1),
                    _buildPaymentTile(
                      PaymentMethodType.stripe,
                      'Credit / Debit Card (Stripe)',
                      'Visa, Mastercard & American Express',
                      Icons.credit_card_rounded,
                      AppColors.stripe,
                      isDark,
                    ),
                    const Divider(height: 1),
                    _buildPaymentTile(
                      PaymentMethodType.cashOnDelivery,
                      'Cash on Delivery',
                      'Pay in cash when your order arrives',
                      Icons.handshake_outlined,
                      activeAccent,
                      isDark,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          );

    final summarySection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
              // 4. Order Summary Preview
              _buildSectionHeader('4. Order Summary', Icons.receipt_long_outlined),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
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
                        Text('Items (${cart.itemCount})'),
                        Text(
                          '${_currencyFormat.format(cart.subtotal)} ETB',
                          style: const TextStyle(
                            fontFeatures: AppTypography.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                    if (cart.discountAmount > 0) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Discount',
                            style: TextStyle(color: AppColors.success),
                          ),
                          Text(
                            '-${_currencyFormat.format(cart.discountAmount)} ETB',
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.w700,
                              fontFeatures: AppTypography.tabularFeatures,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Shipping & Handling'),
                        Text(
                          finalShipping == 0
                              ? 'FREE'
                              : '${_currencyFormat.format(finalShipping)} ETB',
                          style: TextStyle(
                            color: finalShipping == 0 ? AppColors.success : null,
                            fontWeight: FontWeight.w600,
                            fontFeatures: AppTypography.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('VAT (15%)'),
                        Text(
                          '${_currencyFormat.format(cart.taxAmount)} ETB',
                          style: const TextStyle(
                            fontFeatures: AppTypography.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total to Pay',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${_currencyFormat.format(finalTotal)} ETB',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            fontFeatures: AppTypography.tabularFeatures,
                            color: activeAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isWide) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: _buildPlaceOrderButton(isDark),
                ),
              ],
              const SizedBox(height: 32),
            ],
          );

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      bottomNavigationBar: isWide ? null : _buildBottomBar(context, finalTotal, isDark),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWide ? 24.0 : 16.0),
        child: AdaptiveCenteredContainer(
          maxWidth: AppLayout.maxSplitWidth,
          child: Form(
            key: _formKey,
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: leftSections),
                      const SizedBox(width: 24),
                      Expanded(flex: 5, child: summarySection),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      leftSections,
                      summarySection,
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: isDark ? AppColors.accent : AppColors.goldOnLight,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTypography.sectionHeading(context),
        ),
      ],
    );
  }

  Widget _buildPaymentTile(
    PaymentMethodType method,
    String title,
    String subtitle,
    IconData icon,
    Color brandColor,
    bool isDark,
  ) {
    final isSelected = _selectedPaymentMethod == method;

    return InkWell(
      onTap: () => setState(() => _selectedPaymentMethod = method),
      child: RadioListTile<PaymentMethodType>(
        value: method,
        groupValue: _selectedPaymentMethod,
        onChanged: (val) {
          if (val != null) setState(() => _selectedPaymentMethod = val);
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        activeColor: isDark ? AppColors.primaryLight : AppColors.primary,
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: brandColor.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: brandColor, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, double total, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF030806).withValues(alpha: isDark ? 0.50 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Grand Total',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                  Text(
                    '${_currencyFormat.format(total)} ETB',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      fontFeatures: AppTypography.tabularFeatures,
                      color: isDark ? AppColors.primaryLight : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 2,
              child: _buildPlaceOrderButton(isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceOrderButton(bool isDark) {
    return ElevatedButton(
      onPressed: _isPlacingOrder ? null : _handlePlaceOrder,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: _isPlacingOrder
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: isDark ? AppColors.onGold : AppColors.goldLight,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline, size: 20),
                const SizedBox(width: 8),
                Text(
                  _selectedPaymentMethod == PaymentMethodType.telebirr ||
                          _selectedPaymentMethod == PaymentMethodType.cbeBirr
                      ? 'Continue to Payment'
                      : 'Place Order',
                ),
              ],
            ),
    );
  }
}
