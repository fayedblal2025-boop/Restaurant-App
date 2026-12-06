import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// حالات تبديل الثيم
class ThemeState {
  final ThemeMode themeMode;
  const ThemeState(this.themeMode);
}

/// Cubit لإدارة تبديل الثيم (فاتح/داكن/نظام)
class ThemeCubit extends Cubit<ThemeState> {
  static const String _themeKey = 'app_theme';

  ThemeCubit() : super(const ThemeState(ThemeMode.system)) {
    _loadTheme();
  }

  /// تحميل الثيم المحفوظ
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_themeKey) ?? 0;
    emit(ThemeState(ThemeMode.values[themeIndex]));
  }

  /// تغيير الثيم
  Future<void> changeTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, mode.index);
    emit(ThemeState(mode));
  }

  /// تبديل بين الفاتح والداكن
  Future<void> toggleTheme() async {
    final newMode =
        state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await changeTheme(newMode);
  }

  bool get isDark => state.themeMode == ThemeMode.dark;
  bool get isSystem => state.themeMode == ThemeMode.system;
}
