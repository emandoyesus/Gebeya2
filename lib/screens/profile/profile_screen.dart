import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_layout.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_typography.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/gebeya_logo.dart';
import '../auth/auth_screen.dart';
import '../checkout/widgets/delivery_pin_picker_modal.dart';
import '../merchant/merchant_dashboard_screen.dart';
import 'order_history_screen.dart';

class ProfileScreen extends StatelessWidget {
  final Function(int tabIndex)? onNavigateTab;

  const ProfileScreen({super.key, this.onNavigateTab});

  void _showLanguageSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;
    final messenger = ScaffoldMessenger.of(context);

    showModalBottomSheet(
      context: context,
      constraints: const BoxConstraints(maxWidth: 640),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final s = AppStrings.of(sheetContext);
        final localeProvider = sheetContext.watch<LocaleProvider>();
        final currentLanguage = localeProvider.language;

        Future<void> selectLanguage(AppLanguage lang) async {
          await localeProvider.setLanguage(lang);
          if (sheetContext.mounted) {
            Navigator.pop(sheetContext);
          }
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                lang == AppLanguage.amharic
                    ? 'ቋንቋው ወደ አማርኛ ተቀይሯል።'
                    : 'Language changed to English.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }

        return SafeArea(
          top: false,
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
                      s.selectLanguageTitle,
                      style: AppTypography.sectionHeading(sheetContext),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      tooltip: s.close,
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  selected: currentLanguage == AppLanguage.english,
                  selectedTileColor: activeAccent.withValues(alpha: 0.12),
                  leading: Icon(
                    Icons.translate_rounded,
                    color: currentLanguage == AppLanguage.english
                        ? activeAccent
                        : null,
                  ),
                  title: Text(
                    'English',
                    style: AppTypography.listTitle(
                      sheetContext,
                      fontWeight: currentLanguage == AppLanguage.english
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: currentLanguage == AppLanguage.english
                          ? activeAccent
                          : null,
                    ),
                  ),
                  subtitle: Text(
                    'English interface & product names',
                    style: AppTypography.bodyCompact(sheetContext, fontSize: 12.5),
                  ),
                  trailing: currentLanguage == AppLanguage.english
                      ? Icon(Icons.check_circle_rounded, color: activeAccent)
                      : const Icon(Icons.radio_button_unchecked_rounded),
                  onTap: () => selectLanguage(AppLanguage.english),
                ),
                const SizedBox(height: 6),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  selected: currentLanguage == AppLanguage.amharic,
                  selectedTileColor: activeAccent.withValues(alpha: 0.12),
                  leading: Icon(
                    Icons.language_rounded,
                    color: currentLanguage == AppLanguage.amharic
                        ? activeAccent
                        : null,
                  ),
                  title: Text(
                    'አማርኛ (Amharic)',
                    style: AppTypography.listTitle(
                      sheetContext,
                      fontWeight: currentLanguage == AppLanguage.amharic
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: currentLanguage == AppLanguage.amharic
                          ? activeAccent
                          : null,
                    ),
                  ),
                  subtitle: Text(
                    'ሙሉ የአማርኛ ገጽታ እና የምርት ስሞች',
                    style: AppTypography.bodyCompact(sheetContext, fontSize: 12.5),
                  ),
                  trailing: currentLanguage == AppLanguage.amharic
                      ? Icon(Icons.check_circle_rounded, color: activeAccent)
                      : const Icon(Icons.radio_button_unchecked_rounded),
                  onTap: () => selectLanguage(AppLanguage.amharic),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditProfileDialog(BuildContext context, AuthProvider auth) {
    final user = auth.currentUser;
    if (user == null) return;

    final nameController = TextEditingController(text: user.fullName);
    final phoneController = TextEditingController(text: user.phoneNumber);
    final streetController = TextEditingController(text: user.defaultStreet);
    String selectedSubcity = user.defaultSubcity;

    final subcities = [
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

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final activeAccent = isDark ? AppColors.gold : AppColors.primary;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.edit_outlined, color: activeAccent),
                  const SizedBox(width: 8),
                  const Text('Edit Delivery Profile'),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        maxLength: 60,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          counterText: '',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Enter your full name';
                          }
                          if (val.trim().length < 3) {
                            return 'Name must be at least 3 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 20,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          counterText: '',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Enter a contact phone number';
                          }
                          final cleaned = val.replaceAll(RegExp(r'[\s\-\(\)]'), '');
                          if (cleaned.length < 9) {
                            return 'Enter a valid 9+ digit phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: subcities.contains(selectedSubcity) ? selectedSubcity : subcities.first,
                        decoration: const InputDecoration(labelText: 'Subcity'),
                        items: subcities
                            .map((sc) => DropdownMenuItem(value: sc, child: Text(sc)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedSubcity = val);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: streetController,
                        maxLength: 140,
                        decoration: const InputDecoration(
                          labelText: 'Street Address & Landmark',
                          counterText: '',
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Enter a street or nearby landmark'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: () {
                          DeliveryPinPickerModal.show(
                            context: context,
                            initialSubcity: selectedSubcity,
                            onLocationSelected: (point) {
                              setDialogState(() {
                                if (subcities.contains(point.subcity)) {
                                  selectedSubcity = point.subcity;
                                }
                                streetController.text = '${point.landmark} (${point.description})';
                              });
                            },
                          );
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: activeAccent.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: activeAccent.withValues(alpha: 0.30)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.pin_drop_rounded, size: 16, color: activeAccent),
                              const SizedBox(width: 6),
                              Text(
                                'Choose Delivery Landmark',
                                style: AppTypography.cardTitle(
                                  context,
                                  fontSize: 12,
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
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    await auth.updateProfile(
                      fullName: nameController.text.trim(),
                      phoneNumber: phoneController.text.trim(),
                      defaultSubcity: selectedSubcity,
                      defaultStreet: streetController.text.trim(),
                    );
                    if (context.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Delivery profile updated.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = AppStrings.of(context);
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;
    final onActiveAccent = isDark ? AppColors.onGold : AppColors.goldLight;
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final orderCount = context.watch<OrderProvider>().orders.length;
    final wishlistCount = context.watch<WishlistProvider>().count;
    final cartCount = context.watch<CartProvider>().itemCount;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(s.profileTitle),
        actions: [
          if (auth.isAuthenticated)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: s.editProfile,
              onPressed: () => _showEditProfileDialog(context, auth),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 100.0),
        child: AdaptiveCenteredContainer(
          maxWidth: AppLayout.maxSingleColumnWidth,
          child: Column(
            children: [
            // User Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: activeAccent.withValues(alpha: 0.2),
                        child: Icon(
                          auth.isAuthenticated
                              ? Icons.person_rounded
                              : Icons.person_outline_rounded,
                          size: 40,
                          color: activeAccent,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.fullName ?? s.guestCustomer,
                              style: AppTypography.pageTitle(context).copyWith(
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user != null
                                  ? user.email
                                  : s.signInPrompt,
                              style: AppTypography.bodyCompact(
                                context,
                                fontSize: 13,
                              ),
                            ),
                            if (auth.isAuthenticated) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 14,
                                    color: AppColors.forSuccess(isDark: isDark),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      '${user!.phoneNumber} • ${user.defaultSubcity}',
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.metadata(
                                        context,
                                        tabular: true,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!auth.isAuthenticated) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.login_rounded, size: 18),
                        label: Text(
                          s.signInCreateAccount,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: activeAccent,
                          foregroundColor: onActiveAccent,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => AuthScreen.show(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Quick Stats Row (Only shown after sign-in)
            if (auth.isAuthenticated) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildStatCard(
                    context,
                    '$orderCount',
                    orderCount == 1 ? s.orderSingular : s.ordersLabel,
                    Icons.receipt_long_rounded,
                    isDark ? AppColors.gold : AppColors.goldOnLight,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OrderHistoryScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    context,
                    '$wishlistCount',
                    s.savedLabel,
                    Icons.favorite_rounded,
                    isDark ? AppColors.errorDark : AppColors.errorOnLight,
                    () {
                      onNavigateTab?.call(2); // Wishlist is index 2
                    },
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    context,
                    '$cartCount',
                    s.inCartLabel,
                    Icons.shopping_bag_rounded,
                    isDark ? AppColors.successDark : AppColors.primary,
                    () {
                      onNavigateTab?.call(1); // Cart is index 1
                    },
                  ),
                ],
              ),
            ],

            // Account Actions Card (Only shown after sign-in)
            if (auth.isAuthenticated) ...[
              const SizedBox(height: 16),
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
                    ListTile(
                      leading: Icon(Icons.switch_account_rounded, color: activeAccent),
                      title: Text(
                        s.switchAccount,
                        style: AppTypography.listTitle(context),
                      ),
                      subtitle: Text(
                        s.tr('Signed in as ${user?.email}', 'በ${user?.email} ገብተዋል'),
                        style: AppTypography.bodyCompact(context, fontSize: 13),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AuthScreen.show(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.logout_rounded,
                        color: AppColors.forError(isDark: isDark),
                      ),
                      title: Text(
                        s.signOut,
                        style: AppTypography.listTitle(
                          context,
                          color: AppColors.forError(isDark: isDark),
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Sign Out of Gebeya?'),
                            content: const Text(
                              'You\'ll need to sign in again to view your orders and saved addresses.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Stay Signed In'),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.forError(isDark: isDark),
                                  foregroundColor:
                                      isDark ? AppColors.onGold : Colors.white,
                                ),
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  await auth.signOut();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('You have signed out of your account.'),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                                child: const Text('Sign Out'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],

            // Merchant Operations Card (Strictly enforced: only visible to users with merchant role)
            if (user?.role == UserRole.merchant) ...[
              const SizedBox(height: 16),
              Material(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: Icon(
                    Icons.storefront_rounded,
                    color: isDark ? AppColors.accent : AppColors.goldOnLight,
                  ),
                  title: Row(
                    children: [
                      Text(
                        'Merchant Tools',
                        style: AppTypography.listTitle(context),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: (isDark ? AppColors.accent : AppColors.goldOnLight)
                              .withValues(alpha: isDark ? 0.15 : 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'STORE OWNER',
                          style: AppTypography.badge(
                            color: activeAccent,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    'Manage orders, dispatch & inventory',
                    style: AppTypography.bodyCompact(context, fontSize: 13),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => MerchantDashboardScreen.show(context),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Orders, Delivery & Payment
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
                  ListTile(
                    leading: const Icon(Icons.history_rounded),
                    title: Text(
                      s.orderHistoryTracking,
                      style: AppTypography.listTitle(context),
                    ),
                    subtitle: Text(
                      auth.isAuthenticated
                          ? s.tr(
                              'View past receipts and delivery status',
                              'ያለፉ ደረሰኞችን እና የመድረሻ ሁኔታን ይመልከቱ',
                            )
                          : s.tr(
                              'Sign in to view your orders and delivery status',
                              'ትዕዛዞችዎን እና የመድረሻ ሁኔታን ለማየት ይግቡ',
                            ),
                      style: AppTypography.bodyCompact(context, fontSize: 13),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      if (!auth.isAuthenticated) {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Sign in to view your orders and delivery status.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        AuthScreen.show(context);
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const OrderHistoryScreen(),
                          ),
                        );
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(
                      s.savedDeliveryAddress,
                      style: AppTypography.listTitle(context),
                    ),
                    subtitle: Text(
                      user != null
                          ? '${user.defaultStreet}, ${user.defaultSubcity}'
                          : s.tr(
                              'No saved address (Sign in to add)',
                              'የተቀመጠ አድራሻ የለም (ለመጨመር ይግቡ)',
                            ),
                      style: AppTypography.bodyCompact(context, fontSize: 13),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      if (!auth.isAuthenticated) {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Sign in to save and manage your delivery addresses.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        AuthScreen.show(context);
                      } else {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Row(
                              children: [
                                Icon(Icons.location_on, color: activeAccent),
                                const SizedBox(width: 8),
                                const Text('Default Delivery Address'),
                              ],
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user!.fullName,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(user.phoneNumber),
                                const SizedBox(height: 4),
                                Text(user.defaultStreet),
                                Text('${user.defaultSubcity} Subcity, Addis Ababa, Ethiopia'),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _showEditProfileDialog(context, auth);
                                },
                                child: const Text('Edit Address'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.account_balance_wallet_outlined),
                    title: Text(
                      s.paymentMethods,
                      style: AppTypography.listTitle(context),
                    ),
                    subtitle: Text(
                      'Telebirr, CBE Birr, Chapa, Cards, Cash on Delivery',
                      style: AppTypography.bodyCompact(context, fontSize: 13),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Row(
                            children: [
                              Icon(Icons.payment_rounded, color: activeAccent),
                              const SizedBox(width: 8),
                              const Expanded(child: Text('Accepted Payment Methods')),
                            ],
                          ),
                          content: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: Icon(
                                    Icons.phone_android_rounded,
                                    color: AppColors.forTelebirr(isDark: isDark),
                                  ),
                                  title: const Text('Telebirr'),
                                  subtitle: const Text('Direct transfer with SMS reference'),
                                  contentPadding: EdgeInsets.zero,
                                ),
                                ListTile(
                                  leading: Icon(
                                    Icons.account_balance_rounded,
                                    color: AppColors.forCbeBirr(isDark: isDark),
                                  ),
                                  title: const Text('CBE Birr'),
                                  subtitle: const Text('Bank transfer with transaction reference'),
                                  contentPadding: EdgeInsets.zero,
                                ),
                                ListTile(
                                  leading: Icon(
                                    Icons.bolt_rounded,
                                    color: AppColors.forChapa(isDark: isDark),
                                  ),
                                  title: const Text('Chapa'),
                                  subtitle: const Text('Local cards, bank transfers & wallets'),
                                  contentPadding: EdgeInsets.zero,
                                ),
                                ListTile(
                                  leading: Icon(
                                    Icons.credit_card_rounded,
                                    color: AppColors.forStripe(isDark: isDark),
                                  ),
                                  title: const Text('Credit / Debit Card (Stripe)'),
                                  subtitle: const Text('Visa, Mastercard & American Express'),
                                  contentPadding: EdgeInsets.zero,
                                ),
                                ListTile(
                                  leading: Icon(
                                    Icons.handshake_outlined,
                                    color: activeAccent,
                                  ),
                                  title: const Text('Cash on Delivery'),
                                  subtitle: const Text('Pay in cash when your order arrives'),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Done'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Preferences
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
                  SwitchListTile(
                    secondary: Icon(
                      isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      color: isDark ? AppColors.accent : AppColors.goldOnLight,
                    ),
                    title: Text(
                      s.darkMode,
                      style: AppTypography.listTitle(context),
                    ),
                    subtitle: Text(
                      isDark
                          ? s.tr('Forest Pine & Emerald (Active)', 'ጨለማ ገጽታ (ንቁ)')
                          : s.tr('Botanical Ivory Light', 'ብሩህ ገጽታ'),
                      style: AppTypography.bodyCompact(context, fontSize: 13),
                    ),
                    value: isDark,
                    onChanged: (val) {
                      themeProvider.toggleTheme(val);
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.language_rounded,
                      color: isDark ? AppColors.infoDark : AppColors.infoOnLight,
                    ),
                    title: Text(
                      s.languageLabel,
                      style: AppTypography.listTitle(context),
                    ),
                    subtitle: Text(
                      s.languageSubtitle,
                      style: AppTypography.bodyCompact(context, fontSize: 13),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: activeAccent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            localeProvider.isAmharic ? 'አማ' : 'EN',
                            style: AppTypography.badge(
                              color: activeAccent,
                              fontSize: 11,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                    onTap: () => _showLanguageSheet(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.help_outline_rounded,
                      color: isDark ? AppColors.successDark : AppColors.successOnLight,
                    ),
                    title: Text(
                      s.helpAndSupport,
                      style: AppTypography.listTitle(context),
                    ),
                    subtitle: Text(
                      'info@gebeya.et • Mon–Sat Support',
                      style: AppTypography.bodyCompact(context, fontSize: 13),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Row(
                            children: [
                              Icon(Icons.support_agent_rounded, color: activeAccent),
                              const SizedBox(width: 8),
                              const Text('Customer Support'),
                            ],
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Gebeya Help Desk (Addis Ababa)',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(Icons.phone_outlined, size: 16, color: activeAccent),
                                  const SizedBox(width: 8),
                                  const Expanded(child: Text('Toll-Free Hotline: 8900')),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.smartphone_rounded, size: 16, color: activeAccent),
                                  const SizedBox(width: 8),
                                  const Expanded(child: Text('Mobile: +251 91 100 2233')),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.email_outlined, size: 16, color: activeAccent),
                                  const SizedBox(width: 8),
                                  const Expanded(child: Text('Email: support@gebeya.et')),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Mon - Sat: 8:00 AM - 8:00 PM EAT',
                                style: AppTypography.metadata(context, tabular: true),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // App branding footer
            Column(
              children: [
                const GebeyaLogo(
                  size: 64,
                  borderRadius: 16,
                  showWordmark: true,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Gebeya',
                      style: AppTypography.brandWordmark(
                        isDark: isDark,
                        fontSize: 17,
                        color: activeAccent,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(6),
                        border: isDark
                            ? null
                            : Border.all(
                                color: AppColors.goldOnLight.withValues(alpha: 0.45),
                                width: 1,
                              ),
                      ),
                      child: Text(
                        'ገበያ',
                        style: AppTypography.badge(
                          color: AppColors.onGold,
                          fontSize: 11,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'v1.2.0 • Ethiopian Digital Commerce',
                  style: AppTypography.metadata(context, tabular: true),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String value,
    String label,
    IconData icon,
    Color roleColor,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Material(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: isDark ? 0.15 : 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: roleColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: AppTypography.metricValue(
                    context,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: AppTypography.metadata(
                    context,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
