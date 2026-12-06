/// أنواع أدوار المستخدمين في التطبيق
enum UserRole {
  superAdmin('super_admin'),
  restaurantManager('restaurant_manager'),
  kitchenStaff('kitchen_staff'),
  customer('customer'),
  driver('driver');

  final String value;
  const UserRole(this.value);

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.customer,
    );
  }

  bool get isAdmin => this == UserRole.superAdmin;
  bool get isManager => this == UserRole.restaurantManager;
  bool get isKitchen => this == UserRole.kitchenStaff;
  bool get isCustomer => this == UserRole.customer;
  bool get isDriver => this == UserRole.driver;

  /// هل يمكن لهذا الدور الوصول للوحة التحكم؟
  bool get canAccessDashboard =>
      this == UserRole.superAdmin ||
      this == UserRole.restaurantManager ||
      this == UserRole.kitchenStaff;

  /// الاسم بالعربية
  String get arabicName {
    switch (this) {
      case UserRole.superAdmin:
        return 'مدير النظام (Super Admin)';
      case UserRole.restaurantManager:
        return 'مدير المطعم';
      case UserRole.kitchenStaff:
        return 'طاقم المطبخ';
      case UserRole.driver:
        return 'مندوب التوصيل';
      case UserRole.customer:
        return 'العميل';
    }
  }
}
