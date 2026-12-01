import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/api_service.dart';

enum ProductSortOption {
  featured,
  priceLowToHigh,
  priceHighToLow,
  topRated,
  nameAsc,
}

class ProductProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Product> _products = [];
  List<ProductCategory> _categories = [];
  String _selectedCategoryId = 'all';
  String _searchQuery = '';
  ProductSortOption _sortOption = ProductSortOption.featured;
  double? _minPrice;
  double? _maxPrice;
  bool _onlyDiscounted = false;
  bool _onlyInStock = false;
  double? _minRating;
  bool _isLoading = true;

  List<Product> get products => _products;
  List<ProductCategory> get categories => _categories;
  String get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  ProductSortOption get sortOption => _sortOption;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  bool get onlyDiscounted => _onlyDiscounted;
  bool get onlyInStock => _onlyInStock;
  double? get minRating => _minRating;
  bool get isLoading => _isLoading;

  int get activeFilterCount {
    var count = 0;
    if (_selectedCategoryId != 'all') count++;
    if (_minPrice != null || _maxPrice != null) count++;
    if (_onlyDiscounted) count++;
    if (_onlyInStock) count++;
    if (_minRating != null) count++;
    if (_sortOption != ProductSortOption.featured) count++;
    return count;
  }

  bool get hasActiveFilters => activeFilterCount > 0;

  ProductProvider() {
    _initData();
  }

  Future<void> _initData() async {
    _isLoading = true;
    _categories = List<ProductCategory>.from(MockData.categories);
    notifyListeners();

    await _apiService.init();
    await refreshProducts();
  }

  /// Calls GET /api/products and GET /api/categories via ApiService
  Future<void> refreshProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final fetchedProducts = await _apiService.fetchProducts();
      final fetchedCategories = await _apiService.fetchCategories();

      if (fetchedProducts.isNotEmpty) {
        _products = List<Product>.from(fetchedProducts);
      } else if (_products.isEmpty) {
        _products = List<Product>.from(MockData.products);
      }

      if (fetchedCategories.isNotEmpty) {
        _categories = List<ProductCategory>.from(fetchedCategories);
      }
      _updateCategoryCounts();
    } catch (e) {
      debugPrint('Error refreshing products via API: $e');
      if (_products.isEmpty) {
        _products = List<Product>.from(MockData.products);
        _updateCategoryCounts();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _updateCategoryCounts() {
    _categories = MockData.categories.map((cat) {
      if (cat.id == 'all') {
        return cat.copyWith(itemCount: _products.length);
      }
      final count = _products.where((p) => p.category == cat.id).length;
      return cat.copyWith(itemCount: count);
    }).toList();
  }

  void setCategory(String categoryId) {
    if (_selectedCategoryId == categoryId) return;
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOption(ProductSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void setOnlyDiscounted(bool value) {
    if (_onlyDiscounted == value) return;
    _onlyDiscounted = value;
    notifyListeners();
  }

  void applyFilters({
    required String categoryId,
    double? minPrice,
    double? maxPrice,
    required bool onlyDiscounted,
    required bool onlyInStock,
    double? minRating,
    required ProductSortOption sortOption,
  }) {
    _selectedCategoryId = categoryId;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _onlyDiscounted = onlyDiscounted;
    _onlyInStock = onlyInStock;
    _minRating = minRating;
    _sortOption = sortOption;
    notifyListeners();
  }

  void resetFilters({bool clearSearch = false}) {
    _selectedCategoryId = 'all';
    _minPrice = null;
    _maxPrice = null;
    _onlyDiscounted = false;
    _onlyInStock = false;
    _minRating = null;
    _sortOption = ProductSortOption.featured;
    if (clearSearch) {
      _searchQuery = '';
    }
    notifyListeners();
  }

  List<Product> get filteredProducts {
    return filterProducts(
      categoryId: _selectedCategoryId,
      searchQuery: _searchQuery,
      minPrice: _minPrice,
      maxPrice: _maxPrice,
      onlyDiscounted: _onlyDiscounted,
      onlyInStock: _onlyInStock,
      minRating: _minRating,
      sortOption: _sortOption,
    );
  }

  List<Product> filterProducts({
    required String categoryId,
    required String searchQuery,
    double? minPrice,
    double? maxPrice,
    bool onlyDiscounted = false,
    bool onlyInStock = false,
    double? minRating,
    ProductSortOption sortOption = ProductSortOption.featured,
  }) {
    List<Product> list = List<Product>.from(_products);

    if (categoryId != 'all') {
      list = list.where((p) => p.category == categoryId).toList();
    }

    if (searchQuery.trim().isNotEmpty) {
      final query = searchQuery.toLowerCase().trim();
      list = list.where((p) {
        final matchesName = p.name.toLowerCase().contains(query);
        final matchesAmharic = p.nameAmharic.toLowerCase().contains(query);
        final matchesDesc = p.description.toLowerCase().contains(query);
        final matchesCategory = p.category.toLowerCase().contains(query);
        final matchesSpecs = p.specifications.values.any(
          (val) => val.toLowerCase().contains(query),
        );
        return matchesName ||
            matchesAmharic ||
            matchesDesc ||
            matchesCategory ||
            matchesSpecs;
      }).toList();
    }

    if (minPrice != null) {
      list = list.where((p) => p.price >= minPrice).toList();
    }
    if (maxPrice != null) {
      list = list.where((p) => p.price <= maxPrice).toList();
    }
    if (onlyDiscounted) {
      list = list.where((p) => p.hasDiscount).toList();
    }
    if (onlyInStock) {
      list = list.where((p) => p.inStock).toList();
    }
    if (minRating != null) {
      list = list.where((p) => p.rating >= minRating).toList();
    }

    switch (sortOption) {
      case ProductSortOption.featured:
        list.sort((a, b) => (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0));
        break;
      case ProductSortOption.priceLowToHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.priceHighToLow:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSortOption.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case ProductSortOption.nameAsc:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return list;
  }

  List<Product> get featuredProducts =>
      _products.where((p) => p.isFeatured).toList();

  List<Product> get discountProducts {
    final deals = _products.where((p) => p.hasDiscount).toList()
      ..sort((a, b) => b.discountPercentage.compareTo(a.discountPercentage));
    return deals;
  }

  List<Product> getRelatedProducts(Product product) {
    return _products
        .where((p) => p.id != product.id && p.category == product.category)
        .take(4)
        .toList();
  }

  Product? findById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Adds a new product via ApiService and refreshes catalog
  Future<bool> addProduct(Product newProduct) async {
    try {
      final created = await _apiService.addProduct(newProduct);
      if (created != null) {
        _products.insert(0, created);
        _updateCategoryCounts();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error adding product in ProductProvider: $e');
      return false;
    }
  }
}
