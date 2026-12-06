import '../../shared/enums/user_role.dart';

/// فئات حماية وتوجيه المسارات حسب رتب وأدوار المستخدمين
class RouteGuards {
  RouteGuards._();

  /// المسار الرئيسي المخصص لكل دور
  static String getHomeRouteForRole(UserRole role) {
    switch (role) {
      case UserRole.superAdmin:
        return '/admin';
      case UserRole.restaurantManager:
        return '/restaurant';
      case UserRole.kitchenStaff:
        return '/kitchen';
      case UserRole.driver:
        return '/driver';
      case UserRole.customer:
        return '/customer';
    }
  }

  /// التحقق من صلاحية وصول المستخدم لمسار محدد
  static bool canAccessRoute(UserRole role, String path) {
    if (path.startsWith('/admin')) {
      return role == UserRole.superAdmin;
    }
    if (path.startsWith('/restaurant')) {
      return role == UserRole.superAdmin || role == UserRole.restaurantManager;
    }
    if (path.startsWith('/kitchen')) {
      return role == UserRole.superAdmin ||
          role == UserRole.restaurantManager ||
          role == UserRole.kitchenStaff;
    }
    if (path.startsWith('/driver')) {
      return role == UserRole.superAdmin || role == UserRole.driver;
    }
    if (path.startsWith('/customer')) {
      return true; // متاح للجميع
    }
    return true;
  }
}
