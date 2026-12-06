/// مدققات صحة المدخلات والنصوص
class Validators {
  Validators._();

  /// التحقق من صحة البريد الإلكتروني
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني';
    }
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(value.trim())) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  /// التحقق من قوة كلمة المرور
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < 6) {
      return 'كلمة المرور يجب ألا تقل عن 6 خانات';
    }
    return null;
  }

  /// التحقق من صحة رقم الهاتف
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-\+]'), '');
    if (cleaned.length < 9) {
      return 'رقم الهاتف قصير جداً';
    }
    return null;
  }

  /// حقل إلزامي
  static String? validateRequired(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null ? 'يرجى إدخال $fieldName' : 'هذا الحقل إلزامي';
    }
    return null;
  }

  /// التحقق من قيمة رقمية موجبة (للسعر والكمية)
  static String? validatePositiveNumber(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return 'هذا الحقل إلزامي';
    }
    final number = double.tryParse(value);
    if (number == null || number <= 0) {
      return 'يرجى إدخال رقم صحيح أكبر من صفر';
    }
    return null;
  }
}
