import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// حالات تبديل اللغة
class LocaleState {
  final Locale locale;
  const LocaleState(this.locale);
}

/// Cubit لإدارة تبديل اللغة (عربي/إنجليزي)
class LocaleCubit extends Cubit<LocaleState> {
  static const String _localeKey = 'app_locale';

  LocaleCubit() : super(const LocaleState(Locale('ar'))) {
    _loadLocale();
  }

  /// تحميل اللغة المحفوظة
  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_localeKey) ?? 'ar';
    emit(LocaleState(Locale(languageCode)));
  }

  /// تبديل اللغة
  Future<void> changeLocale(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, languageCode);
    emit(LocaleState(Locale(languageCode)));
  }

  /// تبديل بين العربية والإنجليزية
  Future<void> toggleLocale() async {
    final newLang = state.locale.languageCode == 'ar' ? 'en' : 'ar';
    await changeLocale(newLang);
  }

  bool get isArabic => state.locale.languageCode == 'ar';
}
