import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// توسيعات مفيدة لـ BuildContext لتسهيل الوصول للألوان والثيمات
extension BuildContextExt on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
}

/// توسيعات للأرقام وتنسيق العملة
extension DoubleCurrencyExt on double {
  /// تنسيق العملة مع الرمز (مثال: 45.00 ر.س)
  String toCurrency([String symbol = 'ر.س']) {
    return '${toStringAsFixed(2)} $symbol';
  }
}

/// توسيعات التاريخ والوقت
extension DateTimeFormatExt on DateTime {
  /// تنسيق الوقت بالساعات والدقائق (مثال: 02:30 م)
  String toTimeString() {
    return DateFormat('hh:mm a', 'ar').format(this);
  }

  /// تنسيق التاريخ الكامل (مثال: 18 سبتمبر 2026)
  String toFormattedDate() {
    return DateFormat('d MMMM yyyy', 'ar').format(this);
  }
}
