import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';
import 'package:restaurant_app/config/l10n/generated/app_localizations.dart';

import '../../../../../config/themes/app_colors.dart';
import '../../../../auth/presentation/cubits/auth_cubit.dart';
import 'package:restaurant_app/core/di/injection.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/category_cubit.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/menu_cubit.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/screens/restaurant_menu_screen.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_cubit.dart';
import 'package:restaurant_app/features/restaurant/orders_management/presentation/screens/restaurant_orders_screen.dart';
import 'package:restaurant_app/features/restaurant/promotions/presentation/cubits/promotions_cubit.dart';
import 'package:restaurant_app/features/restaurant/promotions/presentation/screens/promotions_management_screen.dart';
import 'package:restaurant_app/features/restaurant/reports/presentation/cubits/reports_cubit.dart';
import 'package:restaurant_app/features/restaurant/reports/presentation/screens/restaurant_reports_screen.dart';
import 'package:restaurant_app/features/driver/trips/presentation/screens/driver_home_screen.dart';
import 'package:restaurant_app/features/restaurant/category_management/presentation/screens/category_management_screen.dart';
import 'package:restaurant_app/features/restaurant/driver_assignment/presentation/screens/driver_assignment_screen.dart';
import 'package:restaurant_app/features/restaurant/user_management/presentation/screens/restaurant_user_management_screen.dart';

/// لوحة تحكم المطعم
class RestaurantDashboardScreen extends StatelessWidget {
  const RestaurantDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Header ───
              FadeInDown(
                duration: const Duration(milliseconds: 500),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '🏪 ${l10n.manageOrders}',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.appName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout_rounded),
                      onPressed: () => context.read<AuthCubit>().logout(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ─── Stats Cards ───
              FadeInUp(
                duration: const Duration(milliseconds: 500),
                delay: const Duration(milliseconds: 100),
                child: Row(
                  children: [
                    _StatCard(
                      title: l10n.newOrders,
                      value: '12',
                      icon: Icons.fiber_new_rounded,
                      color: AppColors.orderPending,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      title: l10n.activeOrders,
                      value: '5',
                      icon: Icons.pending_actions_rounded,
                      color: AppColors.orderPreparing,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              FadeInUp(
                duration: const Duration(milliseconds: 500),
                delay: const Duration(milliseconds: 200),
                child: Row(
                  children: [
                    _StatCard(
                      title: l10n.completedOrders,
                      value: '48',
                      icon: Icons.check_circle_rounded,
                      color: AppColors.orderDelivered,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      title: l10n.dailySales,
                      value: '4,520',
                      icon: Icons.attach_money_rounded,
                      color: AppColors.secondary,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ─── Quick Actions ───
              FadeInUp(
                duration: const Duration(milliseconds: 500),
                delay: const Duration(milliseconds: 300),
                child: Text(
                  'إجراءات سريعة',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              FadeInUp(
                duration: const Duration(milliseconds: 500),
                delay: const Duration(milliseconds: 350),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    _ActionCard(
                      icon: Icons.receipt_long_rounded,
                      label: l10n.manageOrders,
                      color: AppColors.primary,
                      isDark: isDark,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BlocProvider(
                              create: (_) => getIt<OrdersCubit>(),
                              child: const RestaurantOrdersScreen(),
                            ),
                          ),
                        );
                      },
                    ),
                    _ActionCard(
                      icon: Icons.restaurant_menu_rounded,
                      label: l10n.manageMenu,
                      color: AppColors.secondary,
                      isDark: isDark,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MultiBlocProvider(
                              providers: [
                                BlocProvider(create: (_) => getIt<CategoryCubit>()),
                                BlocProvider(create: (_) => getIt<MenuCubit>()),
                              ],
                              child: const RestaurantMenuScreen(),
                            ),
                          ),
                        );
                      },
                    ),
                    _ActionCard(
                      icon: Icons.local_offer_rounded,
                      label: l10n.promotions,
                      color: AppColors.accent,
                      isDark: isDark,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BlocProvider(
                              create: (_) => PromotionsCubit(),
                              child: const PromotionsManagementScreen(),
                            ),
                          ),
                        );
                      },
                    ),
                    _ActionCard(
                      icon: Icons.bar_chart_rounded,
                      label: l10n.reports,
                      color: AppColors.info,
                      isDark: isDark,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BlocProvider(
                              create: (_) => ReportsCubit(),
                              child: const RestaurantReportsScreen(),
                            ),
                          ),
                        );
                      },
                    ),
                    _ActionCard(
                      icon: Icons.category_rounded,
                      label: 'إدارة الفئات',
                      color: Colors.deepOrange,
                      isDark: isDark,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BlocProvider(
                              create: (_) => getIt<CategoryCubit>(),
                              child: const CategoryManagementScreen(),
                            ),
                          ),
                        );
                      },
                    ),
                    _ActionCard(
                      icon: Icons.alt_route_rounded,
                      label: 'توجيه المناديب',
                      color: Colors.indigo,
                      isDark: isDark,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DriverAssignmentScreen(),
                          ),
                        );
                      },
                    ),
                    _ActionCard(
                      icon: Icons.badge_rounded,
                      label: 'طاقم العمل والأدوار',
                      color: AppColors.success,
                      isDark: isDark,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RestaurantUserManagementScreen(),
                          ),
                        );
                      },
                    ),
                    _ActionCard(
                      icon: Icons.delivery_dining_rounded,
                      label: l10n.deliveryTrips,
                      color: AppColors.orderPickedUp,
                      isDark: isDark,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DriverHomeScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: color.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
