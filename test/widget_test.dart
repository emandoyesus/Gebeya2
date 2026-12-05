import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gebeya/constants/app_colors.dart';
import 'package:gebeya/constants/app_theme.dart';
import 'package:gebeya/main.dart';
import 'package:gebeya/models/order.dart';
import 'package:gebeya/models/product.dart';
import 'package:gebeya/models/shipping_address.dart';
import 'package:gebeya/providers/auth_provider.dart';
import 'package:gebeya/providers/cart_provider.dart';
import 'package:gebeya/providers/locale_provider.dart';
import 'package:gebeya/providers/location_provider.dart';
import 'package:gebeya/providers/order_provider.dart';
import 'package:gebeya/providers/product_provider.dart';
import 'package:gebeya/providers/theme_provider.dart';
import 'package:gebeya/providers/wishlist_provider.dart';
import 'package:gebeya/screens/cart/cart_screen.dart';
import 'package:gebeya/screens/checkout/order_success_screen.dart';
import 'package:gebeya/screens/checkout/widgets/delivery_pin_picker_modal.dart';
import 'package:gebeya/screens/explore/explore_screen.dart';
import 'package:gebeya/screens/merchant/widgets/add_product_modal.dart';
import 'package:gebeya/screens/wishlist/wishlist_screen.dart';
import 'package:gebeya/services/local_api_server.dart';
import 'package:gebeya/widgets/app_image.dart';
import 'package:gebeya/widgets/empty_state_widget.dart';
import 'package:gebeya/widgets/gebeya_logo.dart';
import 'package:gebeya/widgets/skeleton_loaders.dart';

Widget _buildApp({MediaQueryData? mediaQueryData}) {
  final app = MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(
        create: (_) => LocationProvider(autoDetectOnInit: false),
      ),
      ChangeNotifierProvider(create: (_) => ProductProvider()),
      ChangeNotifierProvider(create: (_) => CartProvider()),
      ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ChangeNotifierProvider(create: (_) => OrderProvider()),
    ],
    child: const GebeyaApp(),
  );

  if (mediaQueryData != null) {
    return MediaQuery(data: mediaQueryData, child: app);
  }
  return app;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalApiServer().simulatedLatencyMs = 0;
    AppImage.bypassDiskCacheForTest = true;
  });

  tearDown(() {
    LocalApiServer().simulatedLatencyMs = 250;
    AppImage.bypassDiskCacheForTest = false;
  });

  testWidgets('Gebeya app smoke test - AppBar location, search, featured',
      (WidgetTester tester) async {
    await tester.pumpWidget(_buildApp());

    // Initial pump and settle
    await tester.pumpAndSettle();

    // Verify Gebeya flat icon branding and two-line AppBar location header for guests
    expect(find.byType(GebeyaLogo), findsWidgets);
    final appBarLogo = tester.widget<GebeyaLogo>(
      find.descendant(of: find.byType(AppBar), matching: find.byType(GebeyaLogo)),
    );
    expect(appBarLogo.flat, isTrue);
    expect(appBarLogo.showWordmark, isFalse);
    expect(appBarLogo.size, 32);
    expect(find.text('Selam 👋'), findsNothing);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Gebeya')),
      findsNothing,
    );

    // Verify two-line Deliver to block & outlined pin inside AppBar & search placeholder
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Deliver to'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Select location'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.location_on_outlined),
      ),
      findsOneWidget,
    );
    expect(find.text('Search products, brands…'), findsOneWidget);
    expect(find.text('Featured & Trending'), findsOneWidget);
    expect(find.text('Hot Deals'), findsNothing);
    expect(find.text('-50%'), findsWidgets);
    expect(find.text('-35%'), findsWidgets);

    // Verify Navigation Bar items (Home, Cart, Wishlist, Profile)
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('Wishlist'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Verify categories rendered
    expect(find.text('Categories'), findsOneWidget);
  });

  testWidgets('Home grid renders without overflow at 1.4x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildApp(
        mediaQueryData: const MediaQueryData(
          size: Size(360, 780),
          textScaler: TextScaler.linear(1.4),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Skeleton loaders render while products are loading',
      (WidgetTester tester) async {
    LocalApiServer().simulatedLatencyMs = 300;
    await tester.pumpWidget(_buildApp());
    await tester.pump();

    expect(find.byType(ProductCardSkeleton), findsWidgets);

    // Advance simulated latency so timers settle cleanly
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCardSkeleton), findsNothing);
  });

  testWidgets('Manual delivery location editing updates Deliver to bar and pin icon',
      (WidgetTester tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
    expect(find.byIcon(Icons.location_on_rounded), findsNothing);

    await tester.tap(find.text('Select location'));
    await tester.pumpAndSettle();

    expect(find.text('Delivery Location'), findsOneWidget);
    expect(find.text('Quick Select'), findsOneWidget);
    expect(find.text('Custom Street / Note'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'Bole, Addis Ababa',
    );
    await tester.tap(find.text('Save Location'));
    await tester.pumpAndSettle();

    expect(find.text('Deliver to'), findsOneWidget);
    expect(find.text('Bole, Addis Ababa'), findsOneWidget);
    expect(find.byIcon(Icons.location_on_rounded), findsOneWidget);
    expect(find.byIcon(Icons.location_on_outlined), findsNothing);
  });

  testWidgets('Dark mode DeliveryLocationSheet keeps readable chip text and skips raw GPS prefill',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'gebeya_theme_mode': 'dark',
      'gebeya_delivery_location_label_v1': 'GPS (13.480, 39.485)',
      'gebeya_delivery_subcity_v1': 'Bole',
    });

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('GPS (13.480, 39.485)'));
    await tester.pumpAndSettle();

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.controller?.text, isEmpty);

    final boleLabel = tester.widget<Text>(find.text('Bole'));
    expect(boleLabel.style?.color, AppColors.darkTextPrimary);

    final darkChipLabel = AppTheme.darkTheme.chipTheme.labelStyle;
    expect(darkChipLabel, isNotNull);
    final resolvedUnselected = (darkChipLabel as WidgetStateTextStyle).resolve({});
    final resolvedSelected = darkChipLabel.resolve({WidgetState.selected});
    expect(resolvedUnselected.color, AppColors.darkTextPrimary);
    expect(resolvedSelected.color, AppColors.onGold);
  });

  testWidgets('Notification badge dot disappears once unread items are read',
      (WidgetTester tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    final badgeFinder = find.descendant(
      of: find.byTooltip('Notifications'),
      matching: find.byType(Badge),
    );
    expect(tester.widget<Badge>(badgeFinder).isLabelVisible, isTrue);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);

    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('No new notifications right now.'), findsOneWidget);

    // Dismiss modal sheet
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(tester.widget<Badge>(badgeFinder).isLabelVisible, isFalse);
  });

  testWidgets('Search bar filter modal filters products on Home and Explore',
      (WidgetTester tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filter products'));
    await tester.pumpAndSettle();

    expect(find.text('Filter & Sort'), findsOneWidget);
    await tester.ensureVisible(find.text('On Sale Only'));
    await tester.tap(find.text('On Sale Only'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Show '));
    await tester.pumpAndSettle();

    expect(find.text('1'), findsWidgets);

    // Scroll back up to search bar and navigate to ExploreScreen
    await tester.ensureVisible(find.text('Search products, brands…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search products, brands…'));
    await tester.pumpAndSettle();

    expect(find.byType(ExploreScreen), findsOneWidget);
    expect(find.text('Search products, brands…'), findsOneWidget);
  });

  testWidgets('Bottom sheet modals constrain width on desktop and handle landscape',
      (WidgetTester tester) async {
    // Wide desktop
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProductProvider()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  TextButton(
                    onPressed: () => DeliveryPinPickerModal.show(
                      context: context,
                      initialSubcity: 'Bole',
                      onLocationSelected: (_) {},
                    ),
                    child: const Text('Open Map'),
                  ),
                  TextButton(
                    onPressed: () => AddProductModal.show(context),
                    child: const Text('Open Add'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Map'));
    await tester.pumpAndSettle();
    final mapBox = tester.getSize(find.byType(DeliveryPinPickerModal));
    expect(mapBox.width, lessThanOrEqualTo(640));

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    // Short landscape phone
    tester.view.physicalSize = const Size(640, 320);
    await tester.tap(find.text('Open Map'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Add'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('OrderSuccessScreen respects disableAnimations and allows predictive back',
      (WidgetTester tester) async {
    final order = OrderModel(
      id: 'ORD-123456',
      items: const [],
      subtotal: 1000,
      discount: 0,
      shippingFee: 0,
      tax: 150,
      total: 1150,
      shippingAddress: const ShippingAddress(
        fullName: 'Abebe Kebede',
        phoneNumber: '+251 911223344',
        streetAddress: 'Bole Medhanialem',
        city: 'Addis Ababa',
        subcity: 'Bole',
      ),
      paymentMethod: PaymentMethodType.telebirr,
      status: OrderStatus.confirmed,
      createdAt: DateTime(2026, 11, 30, 10, 30),
      estimatedDelivery: DateTime(2026, 12, 2),
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: const Scaffold(body: Text('Home')),
          routes: {
            '/success': (_) => OrderSuccessScreen(order: order),
          },
        ),
      ),
    );

    Navigator.pushNamed(tester.element(find.text('Home')), '/success');
    await tester.pumpAndSettle();
    expect(find.text('Order Placed Successfully!'), findsOneWidget);
    expect(find.byType(PopScope), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HomeScreen displays Option 2 greeting above location when signed in',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'gebeya_auth_current_user_v2': jsonEncode({
        'id': 'usr_demo_01',
        'fullName': 'Emandoyesus Kebede',
        'email': 'emandoyesus@gebeya.et',
        'phoneNumber': '+251 91 123 4567',
        'createdAt': '2026-11-01T10:00:00.000',
      }),
      'gebeya_delivery_location_label_v1': 'Bole, Addis Ababa',
      'gebeya_delivery_subcity_v1': 'Bole',
    });

    await tester.pumpWidget(
      _buildApp(
        mediaQueryData: const MediaQueryData(
          size: Size(360, 780),
          textScaler: TextScaler.linear(1.4),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Selam, Emandoyesus')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Bole, Addis Ababa')),
      findsOneWidget,
    );
    expect(find.text('Selam 👋'), findsNothing);
    expect(find.text('Deliver to'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WishlistScreen and CartScreen share centered empty state and summary layout',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final wishlistProvider = WishlistProvider();
    final cartProvider = CartProvider();
    final productProvider = ProductProvider();

    Widget buildHost(Widget child) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: productProvider),
          ChangeNotifierProvider.value(value: wishlistProvider),
          ChangeNotifierProvider.value(value: cartProvider),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: child,
        ),
      );
    }

    // Empty Wishlist & Empty Cart both center EmptyStateWidget vertically
    await tester.pumpWidget(buildHost(const WishlistScreen()));
    await tester.pumpAndSettle();
    final wishlistEmptyCenterY =
        tester.getCenter(find.byType(EmptyStateWidget)).dy;

    await tester.pumpWidget(buildHost(const CartScreen()));
    await tester.pumpAndSettle();
    final cartEmptyCenterY =
        tester.getCenter(find.byType(EmptyStateWidget)).dy;

    expect((wishlistEmptyCenterY - cartEmptyCenterY).abs(), lessThan(4.0));

    // Populated Wishlist matches Cart's summary bar, AppBar Clear icon, and list card
    const sample = Product(
      id: 'wish_test_1',
      name: 'Yirgacheffe Reserve Coffee',
      description: 'Freshly roasted single-origin highland coffee.',
      price: 1200,
      originalPrice: 1500,
      rating: 4.9,
      imageUrls: [''],
      category: 'ethiopian_heritage',
    );
    wishlistProvider.toggleFavorite(sample);

    await tester.pumpWidget(buildHost(const WishlistScreen()));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Clear Wishlist'), findsOneWidget);
    expect(find.text('Total Value'), findsOneWidget);
    expect(find.text('Add All to Cart (1 item)'), findsOneWidget);
    expect(find.text('Add to Cart'), findsOneWidget);

    await tester.tap(find.text('Add All to Cart (1 item)'));
    await tester.pumpAndSettle();
    expect(cartProvider.itemCount, 1);

    await tester.tap(find.byTooltip('Clear Wishlist'));
    await tester.pumpAndSettle();
    expect(find.text('Clear Wishlist?'), findsOneWidget);
    await tester.tap(find.text('Remove All'));
    await tester.pumpAndSettle();
    expect(wishlistProvider.isEmpty, isTrue);
    expect(find.text('Your wishlist is empty'), findsOneWidget);
  });

  testWidgets('User can switch language to Amharic and back to English with persistence',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    // Open Profile tab and switch to Amharic
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Language / ቋንቋ'));
    await tester.tap(find.text('Language / ቋንቋ'));
    await tester.pumpAndSettle();

    expect(find.text('Choose Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('አማርኛ (Amharic)'), findsOneWidget);

    await tester.tap(find.text('አማርኛ (Amharic)'));
    await tester.pumpAndSettle();

    expect(find.text('ቋንቋው ወደ አማርኛ ተቀይሯል።'), findsOneWidget);
    expect(find.text('አማ'), findsOneWidget);
    expect(find.text('መነሻ'), findsOneWidget);
    expect(find.text('ጋሪ'), findsOneWidget);
    expect(find.text('ተወዳጆች'), findsOneWidget);
    expect(find.text('መገለጫ'), findsWidgets);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('gebeya_language_code'), 'am');

    // Switch to Home tab and verify Amharic UI & catalog nameAmharic values
    await tester.tap(find.text('መነሻ'));
    await tester.pumpAndSettle();

    expect(find.text('ምድቦች'), findsOneWidget);
    expect(find.text('ተመራጭ እና ተወዳጅ ምርቶች'), findsOneWidget);
    expect(find.text('ሁሉም ምርቶች'), findsOneWidget);
    expect(find.text('ሳይበር አኮስቲክስ ሄድፎን'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Switch back to English from Profile tab
    await tester.tap(find.text('መገለጫ').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('ቋንቋ / Language'));
    await tester.tap(find.text('ቋንቋ / Language'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Language changed to English.'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(prefs.getString('gebeya_language_code'), 'en');
  });

  testWidgets('App restores Amharic language preference on launch',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'gebeya_language_code': 'am'});

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.text('መነሻ'), findsOneWidget);
    expect(find.text('ምድቦች'), findsOneWidget);
    expect(find.text('ተመራጭ እና ተወዳጅ ምርቶች'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
