import 'package:flutter/material.dart';
import '../models/order.dart';

class AppColors {
  // Supabase UI Neutrals & Brand - Dark Mode
  static const Color black = Color(0xFF000000);
  static const Color obsidianSurface = Color(0xFF161616); // Supabase background
  static const Color obsidianCard = Color(0xFF1C1C1C); // Supabase surface/card
  static const Color obsidianElevated = Color(0xFF232323); // Elevated elements
  static const Color obsidianBorder = Color(0xFF2E2E2E); // Subtle borders

  // Supabase UI Neutrals - Light Mode
  static const Color alabaster = Color(0xFFEDEDED);
  static const Color alabasterLight = Color(0xFFF8F9FA);
  static const Color alabasterDark = Color(0xFFB0B0B0);

  // Supabase Emerald Brand Tokens
  static const Color gold = Color(0xFF3ECF8E); // Supabase Brand Green (Vibrant)
  static const Color goldLight = Color(0xFF65D8A3);
  static const Color goldDark = Color(0xFF2CA06A);
  static const Color goldOnLight = Color(0xFF24B47E); // Deeper Green for light mode contrast
  static const Color onGold = Color(0xFF000000);

  // Primary & Accent Brand Tokens
  static const Color primary = Color(0xFF24B47E); // Light mode primary
  static const Color primaryLight = Color(0xFF3ECF8E);
  static const Color primaryDark = Color(0xFF1B875F);

  static const Color accent = Color(0xFF3ECF8E);
  static const Color accentLight = Color(0xFF65D8A3);
  static const Color accentDark = Color(0xFF2CA06A);
  static const Color accentOnLight = Color(0xFF24B47E);

  // Status & Semantic Colors (Adjusted for Supabase UI)
  static const Color success = Color(0xFF3ECF8E);
  static const Color successDark = Color(0xFF65D8A3);
  static const Color successOnLight = Color(0xFF24B47E);
  static const Color error = Color(0xFFF24822);
  static const Color errorDark = Color(0xFFFF6B4A);
  static const Color errorOnLight = Color(0xFFD93B18);
  static const Color warning = Color(0xFFFFB224);
  static const Color info = Color(0xFF3D9CFF);
  static const Color infoDark = Color(0xFF66B2FF);
  static const Color infoOnLight = Color(0xFF2088F5);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color violetOnLight = Color(0xFF7C3AED);

  static Color forSuccess({required bool isDark}) =>
      isDark ? successDark : successOnLight;

  static Color forError({required bool isDark}) =>
      isDark ? errorDark : errorOnLight;

  static Color forOrderStatus(OrderStatus status, {required bool isDark}) {
    switch (status) {
      case OrderStatus.pending:
        return isDark ? gold : goldOnLight;
      case OrderStatus.confirmed:
        return isDark ? goldLight : primary;
      case OrderStatus.processing:
        return isDark ? infoDark : infoOnLight;
      case OrderStatus.shipped:
        return isDark ? violet : violetOnLight;
      case OrderStatus.delivered:
        return isDark ? successDark : successOnLight;
      case OrderStatus.cancelled:
        return isDark ? errorDark : errorOnLight;
    }
  }

  static IconData iconForOrderStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.schedule_rounded;
      case OrderStatus.confirmed:
        return Icons.verified_outlined;
      case OrderStatus.processing:
        return Icons.inventory_2_outlined;
      case OrderStatus.shipped:
        return Icons.local_shipping_outlined;
      case OrderStatus.delivered:
        return Icons.check_circle_outline_rounded;
      case OrderStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  // Light theme neutrals (Clean Greys)
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF111111);
  static const Color lightTextSecondary = Color(0xFF666666);
  static const Color lightTextMuted = Color(0xFF888888);
  static const Color lightBorder = Color(0xFFE5E5E5);
  static const Color lightDivider = Color(0xFFEDEDED);

  // Dark theme neutrals (Supabase Studio Foundations)
  static const Color darkBackground = Color(0xFF000000); // True black background
  static const Color darkSurface = Color(0xFF161616); // Elevated surfaces
  static const Color darkCard = Color(0xFF1C1C1C); // Cards
  static const Color darkElevated = Color(0xFF232323);
  static const Color darkTextPrimary = Color(0xFFEDEDED);
  static const Color darkTextSecondary = Color(0xFF999999);
  static const Color darkTextMuted = Color(0xFF707070);
  static const Color darkBorder = Color(0xFF2E2E2E);
  static const Color darkDivider = Color(0xFF232323);
  static const Color shadowDark = Color(0xFF000000);

  // Merchant & Map Tokens
  static const Color merchantBannerDark = Color(0xFF1C1C1C);
  static const Color mapSurfaceDark = Color(0xFF111111);
  static const Color mapSurfaceLight = Color(0xFFE5E5E5);
  static const Color mapRoadDark = Color(0xFF1C1C1C);
  static const Color mapRoadLight = Color(0xFFCCCCCC);
  static const Color mapHighwayDark = Color(0xFF2E2E2E);
  static const Color mapHighwayLight = Color(0xFFAAAAAA);
  static const Color mapGpsOverlay = Color(0xFF000000);

  // Local Payment Gateway & Share Colors
  static const Color telebirr = Color(0xFF0073BC);
  static const Color telebirrDark = Color(0xFF4DB3F7);
  static const Color cbeBirr = Color(0xFF7A1C7D);
  static const Color cbeBirrDark = Color(0xFFD57AD8);
  static const Color chapa = Color(0xFF00C48C);
  static const Color chapaOnLight = Color(0xFF007A56);
  static const Color stripe = Color(0xFF635BFF);
  static const Color stripeDark = Color(0xFF9691FF);
  static const Color whatsappGreen = Color(0xFF127A48);
  static const Color whatsappGreenDark = Color(0xFF25D366);

  static Color forTelebirr({required bool isDark}) =>
      isDark ? telebirrDark : telebirr;

  static Color forCbeBirr({required bool isDark}) =>
      isDark ? cbeBirrDark : cbeBirr;

  static Color forChapa({required bool isDark}) =>
      isDark ? chapa : chapaOnLight;

  static Color forStripe({required bool isDark}) =>
      isDark ? stripeDark : stripe;
}
