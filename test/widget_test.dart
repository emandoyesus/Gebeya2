import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gebeya/main.dart';
import 'package:gebeya/models/order.dart';
import 'package:gebeya/models/shipping_address.dart';
import 'package:gebeya/providers/auth_provider.dart';
import 'package:gebeya/providers/cart_provider.dart';
import 'package:gebeya/providers/order_provider.dart';
import 'package:gebeya/providers/product_provider.dart';
import 'package:gebeya/providers/theme_provider.dart';
import 'package:gebeya/providers/wishlist_provider.dart';
import 'package:gebeya/screens/checkout/order_success_screen.dart';
import 'package:gebeya/screens/checkout/widgets/delivery_pin_picker_modal.dart';
import 'package:gebeya/screens/merchant/widgets/add_product_modal.dart';
import 'package:gebeya/services/local_api_server.dart';
import 'package:gebeya/widgets/gebeya_logo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalApiServer().simulatedLatencyMs = 0;
  });

  tearDown(() {
    LocalApiServer().simulatedLatencyMs = 250;
  });

  testWidgets('Gebeya app smoke test - launches and renders home navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => ProductProvider()),
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => WishlistProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
        ],
        child: const GebeyaApp(),
      ),
    );

    // Initial pump and settle
    await tester.pumpAndSettle();

    // Verify Gebeya logo branding and guest greeting are visible
    expect(find.byType(GebeyaLogo), findsWidgets);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byType(GebeyaLogo)),
      findsOneWidget,
    );
    expect(find.text('Hello, Welcome to Gebeya'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Gebeya')),
      findsNothing,
    );
    expect(find.textContaining('Deliver to'), findsNothing);

    // Verify Navigation Bar items (Home, Cart, Wishlist, Profile)
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('Wishlist'), findsOneWidget);
    // Nav tab displays 'Profile'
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
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => ProductProvider()),
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => WishlistProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
        ],
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 780),
            textScaler: TextScaler.linear(1.4),
          ),
          child: const GebeyaApp(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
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

  testWidgets('HomeScreen displays Welcome back greeting when signed in',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'gebeya_auth_current_user_v2': jsonEncode({
        'id': 'usr_demo_01',
        'fullName': 'Abebe Kebede',
        'email': 'abebe.kebede@gebeya.et',
        'phoneNumber': '+251 91 123 4567',
        'createdAt': '2026-11-01T10:00:00.000',
      }),
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => ProductProvider()),
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => WishlistProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
        ],
        child: const GebeyaApp(),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Welcome back, Abebe'), findsOneWidget);
    expect(find.text('Hello, Welcome to Gebeya'), findsNothing);
  });
}
