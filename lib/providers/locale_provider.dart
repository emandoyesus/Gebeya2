import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category.dart';
import '../models/product.dart';

enum AppLanguage { english, amharic }

class LocaleProvider extends ChangeNotifier {
  static const String _languageKey = 'gebeya_language_code';
  AppLanguage _language = AppLanguage.english;

  AppLanguage get language => _language;
  bool get isAmharic => _language == AppLanguage.amharic;
  String get languageCode => isAmharic ? 'am' : 'en';

  LocaleProvider() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_languageKey);
      final loaded = saved == 'am' ? AppLanguage.amharic : AppLanguage.english;
      if (loaded != _language) {
        _language = loaded;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading language preference: $e');
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _languageKey,
        language == AppLanguage.amharic ? 'am' : 'en',
      );
    } catch (e) {
      debugPrint('Error saving language preference: $e');
    }
  }

  Future<void> toggleAmharic(bool enabled) {
    return setLanguage(enabled ? AppLanguage.amharic : AppLanguage.english);
  }

  String productName(Product product) {
    if (isAmharic && product.nameAmharic.trim().isNotEmpty) {
      return product.nameAmharic;
    }
    return product.name;
  }

  String categoryName(ProductCategory category) {
    if (isAmharic && category.nameAmharic.trim().isNotEmpty) {
      return category.nameAmharic;
    }
    return category.name;
  }
}
