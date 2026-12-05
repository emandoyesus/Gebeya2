# Gebeya (ገበያ) E-Commerce Architecture & Technical Design

This document outlines the architecture, state management patterns, data persistence, navigation flow, and payment gateway integrations of the **Gebeya** Flutter e-commerce application.

---

## 1. Architectural Overview

Gebeya follows a clean, layered state-management architecture built on top of **Provider** (`ChangeNotifier`) and service separation, ensuring clear separation of concerns between UI presentation, business logic, and local data persistence.

```
┌─────────────────────────────────────────────────────────┐
│                    UI Presentation                      │
│   (Screens, Widgets, Material 3, Navigation & Shell)    │
└────────────────────────────┬────────────────────────────┘
                             │ watches / reads
                             ▼
┌─────────────────────────────────────────────────────────┐
│                    Business Logic                       │
│     (ChangeNotifiers: CartProvider, ProductProvider,    │
│      WishlistProvider, OrderProvider, ThemeProvider)    │
└────────────────────────────┬────────────────────────────┘
                             │ persists / loads
                             ▼
┌─────────────────────────────────────────────────────────┐
│                    Data & Storage                       │
│       (Mock Data Repositories & SharedPreferences)      │
└─────────────────────────────────────────────────────────┘
```

---

## 2. State Management (Providers)

All global application state is managed via `ChangeNotifier` classes registered at the root of the widget tree in `lib/main.dart` using `MultiProvider`.

### 2.1 `CartProvider` (Zustand-inspired Store)
* **Responsibility**: Manages shopping cart items, quantities, variant selections (color/size), coupon/promo codes, and cost calculations.
* **Persistence**: Automatically synchronizes cart state to `SharedPreferences` on every mutation (`addItem`, `removeItem`, `updateQuantity`, `clearCart`), ensuring cart items survive app restarts.
* **Computations**:
  * `subtotal`: Sum of item prices multiplied by quantities.
  * `discountAmount`: Computed based on applied promo codes (`GEBEYA10` -> 10%, `WELCOME20` -> 20%, `HABESHA50` -> 50 ETB).
  * `deliveryFee`: Free for orders over 5,000 ETB, standard flat rate otherwise.
  * `tax`: 15% VAT on discounted subtotal.
  * `total`: Final payable amount.

### 2.2 `ProductProvider`
* **Responsibility**: Manages the product catalog, category selection, real-time search filtering across English and Amharic metadata, and multi-criteria sorting (Price, Rating, Popularity, Alphabetical).

### 2.3 `WishlistProvider`
* **Responsibility**: Handles favorite items management with on-device persistence.

### 2.4 `OrderProvider`
* **Responsibility**: Manages checkout processing, order history, and live delivery status tracking (`Confirmed` → `Processing` → `On the Way` → `Delivered`).

### 2.5 `ThemeProvider`
* **Responsibility**: Toggles between Clean Light Mode and Cyber OLED Slate Dark Mode (`0xFF0B132B`) with persistent preference storage.

---

## 3. Directory Structure & Layering

```
lib/
├── main.dart                          # Root MultiProvider & MaterialApp setup
├── constants/
│   ├── app_colors.dart                # Color palettes (Emerald Teal, Cyber Amber)
│   └── app_theme.dart                 # Material 3 light & dark theme configurations
├── models/                            # Immutable data classes with JSON serialization
│   ├── product.dart
│   ├── cart_item.dart
│   ├── category.dart
│   ├── shipping_address.dart
│   └── order.dart
├── providers/                         # Business logic & state change notifiers
│   ├── theme_provider.dart
│   ├── product_provider.dart
│   ├── cart_provider.dart
│   ├── wishlist_provider.dart
│   └── order_provider.dart
├── data/
│   └── mock_data.dart                 # Curated Ethiopian heritage & tech inventory
├── screens/
│   ├── main_shell.dart                # Persistent BottomNavigationBar with badge counts
│   ├── home/                          # Home feed, hero banner, category chips
│   ├── explore/                       # Search and sort filter sheet
│   ├── details/                       # Product gallery, variants, specs
│   ├── cart/                          # Cart management & coupon code engine
│   ├── checkout/                      # Address form, delivery speed, payment gateways
│   └── profile/                       # User stats, order history & detail steppers
└── widgets/                           # Reusable UI components (ProductCard, AppImage, etc.)
```

---

## 4. Payment Gateway Integration Architecture

The checkout module (`lib/screens/checkout/checkout_screen.dart`) supports diverse payment channels tailored to both local Ethiopian markets and international users:
1. **Telebirr**: Ethio Telecom mobile wallet integration stub.
2. **CBE Birr**: Commercial Bank of Ethiopia mobile banking.
3. **Chapa**: Ethiopian fintech gateway (cards & digital wallets).
4. **Stripe**: International credit/debit card processing.
5. **Cash on Delivery (COD)**: Traditional pay-upon-delivery option.

Upon successful transaction authorization, an `Order` object is created via `OrderProvider`, cart items are cleared, and the user is navigated to `OrderSuccessScreen` with live status tracking.

---

## 5. Getting Started & Development

To build and run the application:
```bash
flutter pub get
flutter run
```
