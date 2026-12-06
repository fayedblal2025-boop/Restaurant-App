import 'package:flutter/material.dart';

/// لوحة الألوان الرئيسية للتطبيق
/// أحمر داكن / برتقالي دافئ - ألوان الطعام والشهية
class AppColors {
  AppColors._();

  // ─── Primary Colors (أحمر داكن) ───
  static const Color primary = Color(0xFFC62828);         // Deep Red
  static const Color primaryLight = Color(0xFFEF5350);    // Light Red
  static const Color primaryDark = Color(0xFF8E0000);     // Dark Red
  static const Color primarySurface = Color(0xFFFFF0F0);  // Very Light Red

  // ─── Secondary Colors (برتقالي دافئ) ───
  static const Color secondary = Color(0xFFFF6D00);       // Warm Orange
  static const Color secondaryLight = Color(0xFFFF9E40);  // Light Orange
  static const Color secondaryDark = Color(0xFFC43E00);   // Dark Orange

  // ─── Accent / Gradient ───
  static const Color accent = Color(0xFFFFAB00);          // Amber
  static const Color accentLight = Color(0xFFFFD740);     // Light Amber

  // ─── Light Theme Colors ───
  static const Color backgroundLight = Color(0xFFF8F5F2);   // Warm Off-White
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color inputFillLight = Color(0xFFF5F0ED);
  static const Color shadowLight = Color(0x1A000000);
  static const Color borderLight = Color(0xFFE0D6CF);

  static const Color textPrimaryLight = Color(0xFF1A1110);
  static const Color textSecondaryLight = Color(0xFF5C4F4A);
  static const Color textHintLight = Color(0xFF9E8E86);

  // ─── Dark Theme Colors ───
  static const Color backgroundDark = Color(0xFF121010);    // Deep Dark
  static const Color surfaceDark = Color(0xFF1E1A19);
  static const Color cardDark = Color(0xFF2A2322);
  static const Color inputFillDark = Color(0xFF332B2A);
  static const Color borderDark = Color(0xFF4A3F3D);

  static const Color textPrimaryDark = Color(0xFFF5F0ED);
  static const Color textSecondaryDark = Color(0xFFB8A9A2);
  static const Color textHintDark = Color(0xFF7A6B65);

  // ─── Status Colors ───
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFF66BB6A);
  static const Color warning = Color(0xFFF9A825);
  static const Color warningLight = Color(0xFFFDD835);
  static const Color error = Color(0xFFD32F2F);
  static const Color errorLight = Color(0xFFEF5350);
  static const Color info = Color(0xFF1565C0);
  static const Color infoLight = Color(0xFF42A5F5);

  // ─── Order Status Colors ───
  static const Color orderPending = Color(0xFFF9A825);     // Yellow
  static const Color orderAccepted = Color(0xFF1565C0);    // Blue
  static const Color orderPreparing = Color(0xFFFF6D00);   // Orange
  static const Color orderReady = Color(0xFF7B1FA2);       // Purple
  static const Color orderPickedUp = Color(0xFF00838F);    // Teal
  static const Color orderOnTheWay = Color(0xFF2E7D32);    // Green
  static const Color orderDelivered = Color(0xFF1B5E20);   // Dark Green
  static const Color orderCancelled = Color(0xFFB71C1C);   // Dark Red
  static const Color orderRejected = Color(0xFF4E342E);    // Brown

  // ─── Gradients ───
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmGradient = LinearGradient(
    colors: [Color(0xFFC62828), Color(0xFFFF6D00), Color(0xFFFFAB00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkOverlay = LinearGradient(
    colors: [Color(0x00000000), Color(0xCC000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradientLight = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFFFF5F0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradientDark = LinearGradient(
    colors: [Color(0xFF2A2322), Color(0xFF1E1A19)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Rating Stars ───
  static const Color starFilled = Color(0xFFFFB300);
  static const Color starEmpty = Color(0xFFE0D6CF);
}
