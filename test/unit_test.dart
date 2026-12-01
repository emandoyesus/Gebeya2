import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gebeya/data/mock_data.dart';
import 'package:gebeya/models/cart_item.dart';
import 'package:gebeya/providers/cart_provider.dart';
import 'package:gebeya/providers/location_provider.dart';
import 'package:gebeya/providers/product_provider.dart';
import 'package:gebeya/services/local_api_server.dart';
import 'package:gebeya/services/location_service.dart';

class _DeniedLocationService extends LocationService {
  @override
  Future<LocationLookupResult> getCurrentLocationLabel({
    bool requestPermissionIfNeeded = true,
  }) async {
    return const LocationLookupResult(
      status: LocationLookupStatus.permissionDenied,
    );
  }
}

class _ResolvedLocationService extends LocationService {
  @override
  Future<LocationLookupResult> getCurrentLocationLabel({
    bool requestPermissionIfNeeded = true,
  }) async {
    return const LocationLookupResult(
      status: LocationLookupStatus.resolved,
      label: 'Bole, Addis Ababa',
      subcity: 'Bole',
      latitude: 8.9954,
      longitude: 38.7892,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalApiServer().simulatedLatencyMs = 0;
  });

  tearDown(() {
    LocalApiServer().simulatedLatencyMs = 250;
  });

  group('Gebeya Core Logic Tests', () {
    test('Mock products load with valid categories', () {
      expect(MockData.products.isNotEmpty, true);
      expect(MockData.categories.isNotEmpty, true);

      final yirgacheffe = MockData.products.firstWhere((p) => p.id == 'gebeya_02');
      expect(yirgacheffe.name.contains('Yirgacheffe'), true);
      expect(yirgacheffe.category, 'ethiopian_heritage');
      expect(yirgacheffe.hasDiscount, true);
      expect(yirgacheffe.discountPercentage, greaterThan(0));
    });

    test('CartItem calculates total price correctly', () {
      final product = MockData.products.first;
      final cartItem = CartItem(product: product, quantity: 3);

      expect(cartItem.totalPrice, product.price * 3);
      expect(cartItem.cartItemId, contains(product.id));
    });

    test('Promo codes apply discounts accurately', () {
      final cart = CartProvider();
      final product = MockData.products.first; // price 4950
      cart.addItem(product, quantity: 2); // 9900

      expect(cart.subtotal, 9900.0);

      // Apply 10% coupon
      final applied = cart.applyCoupon('GEBEYA10');
      expect(applied, true);
      expect(cart.discountAmount, 990.0);
      expect(cart.couponDiscountPercentage, 0.10);

      cart.removeCoupon();
      expect(cart.discountAmount, 0.0);
    });

    test('ProductProvider applies price, deal, stock, rating filters and resets', () async {
      final provider = ProductProvider();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(provider.products.length, greaterThan(10));
      expect(provider.hasActiveFilters, false);

      provider.applyFilters(
        categoryId: 'electronics',
        minPrice: 2000,
        maxPrice: 8000,
        onlyDiscounted: true,
        onlyInStock: true,
        minRating: 4.5,
        sortOption: ProductSortOption.priceLowToHigh,
      );

      expect(provider.hasActiveFilters, true);
      expect(provider.activeFilterCount, 6);
      final results = provider.filteredProducts;
      expect(results, isNotEmpty);
      for (final p in results) {
        expect(p.category, 'electronics');
        expect(p.price, greaterThanOrEqualTo(2000));
        expect(p.price, lessThanOrEqualTo(8000));
        expect(p.hasDiscount, true);
        expect(p.inStock, true);
        expect(p.rating, greaterThanOrEqualTo(4.5));
      }

      provider.resetFilters(clearSearch: true);
      expect(provider.hasActiveFilters, false);
      expect(provider.filteredProducts.length, provider.products.length);
    });

    test('LocationProvider falls back to Select location when denied and allows manual edit', () async {
      final provider = LocationProvider(
        locationService: _DeniedLocationService(),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(provider.permissionDenied, true);
      expect(provider.hasSelectedLocation, false);
      expect(provider.displayLocation, 'Select location');

      await provider.setManualLocation('Kazanchis, Addis Ababa');
      expect(provider.hasSelectedLocation, true);
      expect(provider.displayLocation, 'Kazanchis, Addis Ababa');
      expect(provider.subcity, 'Kazanchis');
      expect(provider.permissionDenied, false);
    });

    test('LocationProvider resolves GPS location and formats Placemark', () async {
      final label = LocationService.formatPlacemarkLabel(
        const Placemark(
          subLocality: 'Bole',
          locality: 'Addis Ababa',
          country: 'Ethiopia',
        ),
      );
      expect(label, 'Bole, Addis Ababa');

      final provider = LocationProvider(
        locationService: _ResolvedLocationService(),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(provider.hasSelectedLocation, true);
      expect(provider.displayLocation, 'Bole, Addis Ababa');
      expect(provider.subcity, 'Bole');
    });
  });
}
