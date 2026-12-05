import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../providers/locale_provider.dart';

class AppStrings {
  final bool isAmharic;

  const AppStrings({required this.isAmharic});

  static LocaleProvider? _maybeProvider(
    BuildContext context, {
    required bool listen,
  }) {
    try {
      return Provider.of<LocaleProvider>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  static AppStrings of(BuildContext context) {
    final provider = _maybeProvider(context, listen: true);
    return AppStrings(isAmharic: provider?.isAmharic ?? false);
  }

  static AppStrings read(BuildContext context) {
    final provider = _maybeProvider(context, listen: false);
    return AppStrings(isAmharic: provider?.isAmharic ?? false);
  }

  String tr(String en, String am) => isAmharic ? am : en;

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

  // Navigation
  String get navHome => tr('Home', 'መነሻ');
  String get navCart => tr('Cart', 'ጋሪ');
  String get navWishlist => tr('Wishlist', 'ተወዳጆች');
  String get navProfile => tr('Profile', 'መገለጫ');

  // Common
  String get close => tr('Close', 'ዝጋ');
  String get cancel => tr('Cancel', 'ተው');
  String get done => tr('Done', 'ተጠናቋል');
  String get reset => tr('Reset', 'ዳግም አስጀምር');
  String get clearAll => tr('Clear all', 'ሁሉንም አጽዳ');
  String get inStock => tr('In Stock', 'በመጋዘን አለ');
  String get outOfStock => tr('Out of Stock', 'አልቋል');
  String get loading => tr('Loading…', 'በመጫን ላይ…');
  String get viewCart => tr('View Cart', 'ጋሪውን ይመልከቱ');
  String get addToCart => tr('Add to Cart', 'ወደ ጋሪ ጨምር');
  String get free => tr('FREE', 'ነፃ');

  String itemCountLabel(int count) => isAmharic
      ? '$count ${count == 1 ? 'እቃ' : 'እቃዎች'}'
      : '$count ${count == 1 ? 'item' : 'items'}';

  String resultCountLabel(int count) => isAmharic
      ? '$count ${count == 1 ? 'ውጤት' : 'ውጤቶች'}'
      : '$count ${count == 1 ? 'result' : 'results'}';

  String showResultsLabel(int count) => isAmharic
      ? '$count ${count == 1 ? 'ውጤት' : 'ውጤቶችን'} አሳይ'
      : 'Show $count ${count == 1 ? 'Result' : 'Results'}';

  // Home
  String get deliverTo => tr('Deliver to', 'መድረሻ ቦታ');
  String get detectingLocation => tr('Detecting location…', 'ቦታ በመፈለግ ላይ…');
  String greetingName(String name) => tr('Selam, $name', 'ሰላም፣ $name');
  String get notifications => tr('Notifications', 'ማሳወቂያዎች');
  String get noNotifications =>
      tr('No new notifications right now.', 'በአሁኑ ጊዜ አዲስ ማሳወቂያ የለም።');
  String get featuredNotificationTitle =>
      tr('Featured Picks Available', 'ተመራጭ ምርቶች ተዘጋጅተዋል');
  String get featuredNotificationBody => tr(
        'Explore new markdowns on CyberAcoustics headphones and Yirgacheffe coffee.',
        'በሳይበር አኮስቲክስ ሄድፎን እና በይርጋጨፌ ቡና ላይ አዲስ ቅናሾችን ይመልከቱ።',
      );
  String get justNow => tr('Just now', 'አሁን');
  String get searchPlaceholder =>
      tr('Search products, brands…', 'ምርቶችን፣ ብራንዶችን ይፈልጉ…');
  String get filterProducts => tr('Filter products', 'ምርቶችን አጣራ');
  String get categories => tr('Categories', 'ምድቦች');
  String get browseAll => tr('Browse all', 'ሁሉንም ይመልከቱ');
  String get showAll => tr('Show all', 'ሁሉንም አሳይ');
  String get featuredAndTrending =>
      tr('Featured & Trending', 'ተመራጭ እና ተወዳጅ ምርቶች');
  String get allProducts => tr('All Products', 'ሁሉም ምርቶች');
  String get products => tr('Products', 'ምርቶች');
  String get noMatchingProducts =>
      tr('No matching products', 'ተዛማጅ ምርቶች አልተገኙም');
  String get noMatchingProductsSubtitle => tr(
        'No items match your active filters. Reset filters to see all products again.',
        'ከመረጡት ማጣሪያ ጋር የሚዛመድ ምርት አልተገኘም። ሁሉንም ምርቶች ለማየት ማጣሪያውን ያጽዱ።',
      );
  String get resetFilters => tr('Reset Filters', 'ማጣሪያዎችን አጽዳ');

  // Delivery Location Sheet
  String get deliveryLocation => tr('Delivery Location', 'የመድረሻ አድራሻ');
  String get deliveryLocationRoutingHint => tr(
        'Subcity choice sets Addis Ababa delivery routing',
        'የክፍለ ከተማ ምርጫ የአዲስ አበባ መላኪያ መስመርን ያስተካክላል',
      );
  String get quickSelect => tr('Quick Select', 'ፈጣን ምርጫ');
  String get quickSelectHint => tr(
        'Use GPS, pick a landmark, or tap an area to set dispatch routing.',
        'ጂፒኤስ ይጠቀሙ፣ ታዋቂ ቦታ ይምረጡ ወይም አካባቢዎን ይንኩ።',
      );
  String get useGps => tr('Use GPS', 'ጂፒኤስ ተጠቀም');
  String get pickLandmark => tr('Pick Landmark', 'ቦታ ምረጥ');
  String get openSettings => tr('Open Settings', 'ቅንብሮችን ክፈት');
  String get customStreetNote =>
      tr('Custom Street / Note', 'የመንገድ ስም / ማስታወሻ');
  String get deliveryAddressHint => tr(
        'e.g., Bole Medhanialem, Addis Ababa',
        'ለምሳሌ፡ ቦሌ መድኃኔዓለም፣ አዲስ አበባ',
      );
  String get clearLocation => tr('Clear location', 'አድራሻ አጽዳ');
  String get saveLocation => tr('Save Location', 'አድራሻ አስቀምጥ');

  // Explore & Filter
  String get exploreAndSearch => tr('Explore & Search', 'ያስሱ እና ይፈልጉ');
  String get sortProducts => tr('Sort Products', 'ምርቶችን ደርድር');
  String get sortProductsBy => tr('Sort Products By', 'ምርቶችን በሚከተለው ደርድር');
  String get sortFeatured => tr('Featured & Popular', 'ተመራጭ እና ታዋቂ');
  String get sortPriceLowHigh => tr('Price: Low to High', 'ዋጋ፡ ከዝቅተኛ ወደ ከፍተኛ');
  String get sortPriceHighLow => tr('Price: High to Low', 'ዋጋ፡ ከከፍተኛ ወደ ዝቅተኛ');
  String get sortTopRated =>
      tr('Top Rated (Customer Reviews)', 'ከፍተኛ ደረጃ የተሰጣቸው');
  String get sortNameAsc => tr('Product Name (A - Z)', 'የምርት ስም (A - Z)');
  String get filterAndSort => tr('Filter & Sort', 'ማጣሪያ እና ድርደራ');
  String get categoryLabel => tr('Category', 'ምድብ');
  String get priceRangeEtb => tr('Price Range (ETB)', 'የዋጋ ክልል (ብር)');
  String get anyPrice => tr('Any price', 'ማንኛውም ዋጋ');
  String get any => tr('Any', 'ሁሉም');
  String get under5000 => tr('Under 5,000', 'ከ5,000 በታች');
  String get dealsAndAvailability =>
      tr('Deals & Availability', 'ቅናሽ እና መኖር');
  String get onSale => tr('On Sale', 'በቅናሽ');
  String get onSaleOnly => tr('On Sale Only', 'ቅናሽ ያላቸው ብቻ');
  String get inStockOnly => tr('In Stock Only', 'በመጋዘን ያሉ ብቻ');
  String get minimumRating => tr('Minimum Rating', 'ዝቅተኛ ደረጃ');
  String get anyRating => tr('Any Rating', 'ማንኛውም ደረጃ');
  String get sortBy => tr('Sort By', 'ደርድር በ');
  String get clearFilters => tr('Clear Filters', 'ማጣሪያዎችን አጽዳ');

  // Cart
  String get shoppingCart => tr('Shopping Cart', 'የግዢ ጋሪ');
  String get clearCart => tr('Clear Cart', 'ጋሪውን አጽዳ');
  String get clearCartTitle => tr('Clear Cart?', 'ጋሪው ይጽዳ?');
  String clearCartConfirm(int count) => isAmharic
      ? 'ሁሉንም ${itemCountLabel(count)} ከጋሪዎ ላይ ማስወገድ ይፈልጋሉ? ይህን መመለስ አይቻልም።'
      : 'Remove all ${itemCountLabel(count)} from your cart? This cannot be undone.';
  String get keepItems => tr('Keep Items', 'እቃዎቹን አቆይ');
  String get removeAll => tr('Remove All', 'ሁሉንም አስወግድ');
  String get cartEmptyTitle => tr('Your cart is empty', 'ጋሪዎ ባዶ ነው');
  String get cartEmptySubtitle => tr(
        'Add items you\'d like to buy, and they\'ll appear here when you\'re ready to check out.',
        'መግዛት የሚፈልጉትን ምርቶች ይጨምሩ፤ ለመክፈል ሲዘጋጁ እዚህ ይታያሉ።',
      );
  String get startShopping => tr('Start Shopping', 'ግዢ ይጀምሩ');
  String get havePromoCode => tr('Have a Promo Code?', 'የቅናሽ ኮድ አለዎት?');
  String get promoCodeLabel => tr('Promo code', 'የቅናሽ ኮድ');
  String get applyCode => tr('Apply Code', 'ኮዱን ተጠቀም');
  String get subtotal => tr('Subtotal', 'ንዑስ ድምር');
  String get discount => tr('Discount', 'ቅናሽ');
  String get deliveryFee => tr('Delivery Fee', 'የመላኪያ ክፍያ');
  String get vat15 => tr('VAT (15%)', 'ተ.እ.ታ (15%)');
  String get totalToPay => tr('Total to Pay', 'ጠቅላላ ክፍያ');
  String proceedToCheckout(int count) => isAmharic
      ? 'ወደ ክፍያ ቀጥል (${itemCountLabel(count)})'
      : 'Proceed to Checkout (${itemCountLabel(count)})';

  // Wishlist
  String get myWishlist => tr('My Wishlist', 'የምኞት ዝርዝር');
  String get clearWishlist => tr('Clear Wishlist', 'ዝርዝሩን አጽዳ');
  String get clearWishlistTitle => tr('Clear Wishlist?', 'የምኞት ዝርዝሩ ይጽዳ?');
  String clearWishlistConfirm(int count) => isAmharic
      ? 'ሁሉንም ${itemCountLabel(count)} ከምኞት ዝርዝርዎ ላይ ማስወገድ ይፈልጋሉ? ይህን መመለስ አይቻልም።'
      : 'Remove all ${itemCountLabel(count)} from your wishlist? This cannot be undone.';
  String get wishlistEmptyTitle =>
      tr('Your wishlist is empty', 'የምኞት ዝርዝርዎ ባዶ ነው');
  String get wishlistEmptySubtitle => tr(
        'Save items you love by tapping the heart icon on any product. They\'ll show up right here.',
        'የሚወዷቸውን ምርቶች የልብ ምልክቱን በመንካት ያስቀምጡ። እዚህ ይታያሉ።',
      );
  String get exploreCollection => tr('Explore Collection', 'ስብስቡን ይመልከቱ');
  String get savedItems => tr('Saved Items', 'የተቀመጡ እቃዎች');
  String get activeDiscounts => tr('Active Discounts', 'ያሉ ቅናሾች');
  String get totalValue => tr('Total Value', 'ጠቅላላ ዋጋ');
  String addAllToCartLabel(int count) => isAmharic
      ? 'ሁሉንም ወደ ጋሪ ጨምር (${itemCountLabel(count)})'
      : 'Add All to Cart (${itemCountLabel(count)})';

  // Product Detail
  String get aboutThisItem => tr('About this item', 'ስለዚህ ምርት');
  String get productSpecs => tr('Product Specifications', 'የምርት ዝርዝር መግለጫ');
  String get buyNow => tr('Buy Now', 'አሁን ግዛ');

  // Profile & Language
  String get profileTitle => tr('Profile', 'መገለጫ');
  String get editProfile => tr('Edit Profile', 'መገለጫ አስተካክል');
  String get guestCustomer => tr('Guest Customer', 'እንግዳ ደንበኛ');
  String get signInPrompt => tr(
        'Sign in to sync your delivery address and orders',
        'የመድረሻ አድራሻዎን እና ትዕዛዞችዎን ለማመሳሰል ይግቡ',
      );
  String get signInCreateAccount =>
      tr('Sign In / Create Account', 'ይግቡ / መለያ ይፍጠሩ');
  String get ordersLabel => tr('Orders', 'ትዕዛዞች');
  String get orderSingular => tr('Order', 'ትዕዛዝ');
  String get savedLabel => tr('Saved', 'የተቀመጡ');
  String get inCartLabel => tr('In Cart', 'በጋሪ ውስጥ');
  String get switchAccount => tr('Switch Account', 'መለያ ቀይር');
  String get signOut => tr('Sign Out', 'ውጣ');
  String get merchantTools => tr('Merchant Tools', 'የነጋዴ መሳሪያዎች');
  String get orderHistoryTracking =>
      tr('Order History & Tracking', 'የትዕዛዝ ታሪክ እና ክትትል');
  String get savedDeliveryAddress =>
      tr('Saved Delivery Address', 'የተቀመጠ የመድረሻ አድራሻ');
  String get paymentMethods => tr('Payment Methods', 'የክፍያ ዘዴዎች');
  String get darkMode => tr('Dark Mode', 'ጨለማ ገጽታ');
  String get languageLabel => tr('Language / ቋንቋ', 'ቋንቋ / Language');
  String get languageSubtitle =>
      isAmharic ? 'አማርኛ (ንቁ)' : 'English (Active)';
  String get selectLanguageTitle => tr('Choose Language', 'ቋንቋ ይምረጡ');
  String get languageChangedMessage => isAmharic
      ? 'ቋንቋው ወደ አማርኛ ተቀይሯል።'
      : 'Language changed to English.';
  String get helpAndSupport =>
      tr('Help & Customer Support', 'እገዛ እና የደንበኞች ድጋፍ');
}
