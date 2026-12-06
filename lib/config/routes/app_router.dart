import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubits/auth_cubit.dart';
import '../../features/auth/presentation/cubits/auth_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/customer/home/presentation/screens/customer_home_screen.dart';
import '../../features/restaurant/dashboard/presentation/screens/restaurant_dashboard_screen.dart';
import '../../features/kitchen/orders_view/presentation/screens/kitchen_orders_screen.dart';
import '../../features/driver/trips/presentation/screens/driver_home_screen.dart';
import '../../features/admin/app_settings/presentation/screens/admin_dashboard_screen.dart';
import '../../shared/enums/user_role.dart';

/// إعداد GoRouter مع Route Guards
class AppRouter {
  final AuthCubit authCubit;

  AppRouter({required this.authCubit});

  late final GoRouter router = GoRouter(
    initialLocation: '/login',
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (context, state) {
      final authState = authCubit.state;
      final isAuthenticated = authState is AuthAuthenticated;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/otp';

      // إذا لم يسجل الدخول ويحاول الوصول لصفحة محمية
      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }

      // إذا سجل الدخول ويحاول الوصول لصفحة المصادقة
      if (isAuthenticated && isAuthRoute) {
        return _getHomeRouteForRole(authState.user.role);
      }

      return null;
    },
    routes: [
      // ─── Auth Routes ───
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/otp',
        name: 'otp',
        builder: (context, state) {
          final phone = state.extra as String? ?? '';
          return OtpScreen(phone: phone);
        },
      ),

      // ─── Customer Routes ───
      GoRoute(
        path: '/customer',
        name: 'customer-home',
        builder: (context, state) => const CustomerHomeScreen(),
      ),

      // ─── Restaurant Manager Routes ───
      GoRoute(
        path: '/restaurant',
        name: 'restaurant-dashboard',
        builder: (context, state) => const RestaurantDashboardScreen(),
      ),

      // ─── Kitchen Staff Routes ───
      GoRoute(
        path: '/kitchen',
        name: 'kitchen-orders',
        builder: (context, state) => const KitchenOrdersScreen(),
      ),

      // ─── Driver Routes ───
      GoRoute(
        path: '/driver',
        name: 'driver-home',
        builder: (context, state) => const DriverHomeScreen(),
      ),

      // ─── Super Admin Routes ───
      GoRoute(
        path: '/admin',
        name: 'admin-dashboard',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
    ],
  );

  /// الحصول على المسار الرئيسي حسب الدور
  String _getHomeRouteForRole(UserRole role) {
    switch (role) {
      case UserRole.customer:
        return '/customer';
      case UserRole.restaurantManager:
        return '/restaurant';
      case UserRole.kitchenStaff:
        return '/kitchen';
      case UserRole.driver:
        return '/driver';
      case UserRole.superAdmin:
        return '/admin';
    }
  }
}

/// Helper لتحويل Stream إلى Listenable لـ GoRouter refresh
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
