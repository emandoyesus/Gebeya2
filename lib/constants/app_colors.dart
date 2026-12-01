import 'package:flutter/material.dart';
import '../models/order.dart';

class AppColors {
  // Nocturnal Deep Forest Pine & Vibrant Emerald Luxury Palette
  static const Color black = Color(0xFF08110E); // Deepest Pine Ink
  static const Color obsidianSurface = Color(0xFF0B1512); // Nocturnal Pine Surface
  static const Color obsidianCard = Color(0xFF101D19); // Deep Pine Card / Search Fill
  static const Color obsidianElevated = Color(0xFF162822); // Elevated Pine Container & Pills
  static const Color obsidianBorder = Color(0xFF1E352D); // Subtle Deep Pine Hairline Border

  // Alabaster & Botanical Neutrals
  static const Color alabaster = Color(0xFFE3DAC9); // Warm Alabaster
  static const Color alabasterLight = Color(0xFFF5F6F2); // Botanical Ivory Canvas
  static const Color alabasterDark = Color(0xFFC5CFCB); // Muted Sage Alabaster

  // Signature Emerald Accent Tokens (Dark & Light WCAG AA paired)
  static const Color gold = Color(0xFF3DD69E); // Vibrant Emerald Accent (Dark Mode)
  static const Color goldLight = Color(0xFF9BF0CC); // Luminous Mint-Emerald (On Forest Primary)
  static const Color goldDark = Color(0xFF26A979); // Deep Burnished Emerald
  static const Color goldOnLight = Color(0xFF116948); // Deep Emerald (>=6.1:1 on Light)
  static const Color onGold = Color(0xFF040A08); // Obsidian Pine Ink on Emerald Surfaces

  // Primary & Accent Brand Tokens
  static const Color primary = Color(0xFF16382E); // Deep Forest Emerald Anchor
  static const Color primaryLight = Color(0xFF3DD69E); // Vibrant Emerald Accent (Dark Mode)
  static const Color primaryDark = Color(0xFF081611); // Midnight Emerald Anchor

  static const Color accent = Color(0xFF3DD69E); // Vibrant Emerald Accent
  static const Color accentLight = Color(0xFF9BF0CC);
  static const Color accentDark = Color(0xFF26A979);
  static const Color accentOnLight = Color(0xFF116948);

  // Status & Semantic Colors (paired for >=4.5:1 WCAG AA in Dark & Light)
  static const Color success = Color(0xFF2FA37C);
  static const Color successDark = Color(0xFF49C99B);
  static const Color successOnLight = Color(0xFF146C4E);
  static const Color error = Color(0xFFDC4B43);
  static const Color errorDark = Color(0xFFFF7A72);
  static const Color errorOnLight = Color(0xFFB42318);
  static const Color warning = Color(0xFFF2BF66);
  static const Color info = Color(0xFF4A90D9);
  static const Color infoDark = Color(0xFF6CB4F5);
  static const Color infoOnLight = Color(0xFF1D5FA7);
  static const Color violet = Color(0xFFB79EFF);
  static const Color violetOnLight = Color(0xFF5B3CC4);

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

  // Light theme neutrals (Botanical Ivory Canvas)
  static const Color lightBackground = Color(0xFFF5F6F2); // Soft Botanical Ivory
  static const Color lightSurface = Color(0xFFFFFFFF); // Crisp White Surface
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF0F1D18); // Deep Forest Ink
  static const Color lightTextSecondary = Color(0xFF435750); // Botanical Slate
  static const Color lightTextMuted = Color(0xFF5A6D66); // Sage Stone (>= 5.1:1 on #F5F6F2)
  static const Color lightBorder = Color(0xFFD7E0DC); // Soft Sage Outline
  static const Color lightDivider = Color(0xFFE5ECE8);

  // Dark theme neutrals (Midnight Forest Pine Foundations)
  static const Color darkBackground = Color(0xFF070E0C); // Midnight Forest Canvas
  static const Color darkSurface = Color(0xFF0B1512); // Nocturnal Pine Nav & Sheet Surface
  static const Color darkCard = Color(0xFF101D19); // Deep Forest Card Surface
  static const Color darkElevated = Color(0xFF162822); // Elevated Pine Container
  static const Color darkTextPrimary = Color(0xFFF2F5F3); // Crisp Warm Off-White
  static const Color darkTextSecondary = Color(0xFFB8C7C1); // Muted Sage-Tinted Light Text
  static const Color darkTextMuted = Color(0xFF7A9188); // Deep Sage Gray
  static const Color darkBorder = Color(0xFF1E352D); // Subtle Deep Pine Border
  static const Color darkDivider = Color(0xFF152620);
  static const Color darkGlow = Color(0x3D3DD69E); // Emerald Aura Glow
  static const Color shadowDark = Color(0xFF030806); // Deep Pine Elevation Shadow

  // Merchant & Map Tokens
  static const Color merchantBannerStartDark = Color(0xFF10241D);
  static const Color merchantBannerEndDark = Color(0xFF08120F);
  static const Color mapSurfaceDark = Color(0xFF08120F);
  static const Color mapSurfaceLight = Color(0xFFE7EDE9);
  static const Color mapRoadDark = Color(0xFF13261F);
  static const Color mapRoadLight = Color(0xFFCCD7D2);
  static const Color mapHighwayDark = Color(0xFF1B352C);
  static const Color mapHighwayLight = Color(0xFF9EB2AA);
  static const Color mapGpsOverlay = Color(0xFF050B09);

  // Local Payment Gateway & Share Colors (paired for WCAG AA in Light & Dark)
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
