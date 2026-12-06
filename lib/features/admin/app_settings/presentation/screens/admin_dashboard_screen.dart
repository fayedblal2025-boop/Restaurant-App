import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/di/injection.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/core/widgets/app_empty_state.dart';
import 'package:restaurant_app/core/widgets/app_error_widget.dart';
import 'package:restaurant_app/core/widgets/app_text_field.dart';
import 'package:restaurant_app/core/widgets/loading_indicator.dart';
import 'package:restaurant_app/features/admin/presentation/cubits/admin_cubit.dart';
import 'package:restaurant_app/features/admin/presentation/cubits/admin_state.dart';
import 'package:restaurant_app/features/auth/domain/entities/user_entity.dart';
import 'package:restaurant_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:restaurant_app/shared/cubits/locale_cubit.dart';
import 'package:restaurant_app/shared/cubits/theme_cubit.dart';
import 'package:restaurant_app/shared/enums/user_role.dart';
import 'package:restaurant_app/features/admin/restaurant_management/presentation/screens/admin_restaurant_management_screen.dart';
import 'package:restaurant_app/features/admin/system_users/presentation/screens/admin_system_users_screen.dart';

/// لوحة تحكم المدير العام المتقدمة (Super Admin Dashboard)
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<AdminCubit>()..loadAdminData(),
      child: const _AdminDashboardView(),
    );
  }
}

class _AdminDashboardView extends StatefulWidget {
  const _AdminDashboardView();

  @override
  State<_AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<_AdminDashboardView>
    with SingleTickerProviderStateMixin {
  int _currentNavIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        elevation: 1,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'لوحة المدير العام',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Super Admin Control Center',
                  style: TextStyle(fontSize: 11, color: AppColors.primaryLight),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? AppColors.accent : AppColors.primary,
            ),
            tooltip: 'تبديل المظهر',
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            tooltip: 'تسجيل الخروج',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state is AdminLoading) {
            return const LoadingIndicator(message: 'جاري تحميل بيانات النظام والإدارة...');
          }

          if (state is AdminError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<AdminCubit>().loadAdminData(),
            );
          }

          if (state is AdminLoaded) {
            return IndexedStack(
              index: _currentNavIndex,
              children: [
                _buildAnalyticsTab(context, state, isDark),
                _buildUsersTab(context, state, isDark),
                _buildSettingsTab(context, state, isDark),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentNavIndex,
          onTap: (index) => setState(() => _currentNavIndex = index),
          selectedItemColor: AppColors.primary,
          unselectedItemColor: isDark ? AppColors.textHintDark : AppColors.textHintLight,
          backgroundColor: Colors.transparent,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics_rounded),
              label: 'الإحصائيات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_alt_outlined),
              activeIcon: Icon(Icons.people_alt_rounded),
              label: 'المستخدمين والأدوار',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings_rounded),
              label: 'إعدادات النظام',
            ),
          ],
        ),
      ),
      floatingActionButton: _currentNavIndex == 1
          ? FloatingActionButton.extended(
              onPressed: () => _showAddUserDialog(context),
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.person_add_rounded, color: Colors.white),
              label: const Text('إضافة مستخدم', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // 1. ANALYTICS & STATS TAB
  // ══════════════════════════════════════════════════════════════════
  Widget _buildAnalyticsTab(BuildContext context, AdminLoaded state, bool isDark) {
    final stats = state.stats;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Welcome
          FadeInDown(
            duration: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'مرحباً بك مجدداً، المدير العام 👋',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'نظام المبيعات والطلبات يعمل بأعلى كفاءة لليوم الحالي.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
                        SizedBox(width: 6),
                        Text('النظام متصل', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'مؤشرات الأداء اليومية',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // 4 Grid Stat Cards
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _statCard(
                title: 'مبيعات اليوم',
                value: '${(stats['todaySales'] as num?)?.toStringAsFixed(2) ?? "0.00"} ر.س',
                icon: Icons.monetization_on_rounded,
                color: AppColors.success,
                isDark: isDark,
              ),
              _statCard(
                title: 'الطلبات النشطة',
                value: '${stats['activeOrders'] ?? 0}',
                icon: Icons.pending_actions_rounded,
                color: AppColors.secondary,
                isDark: isDark,
              ),
              _statCard(
                title: 'الطلبات المكتملة',
                value: '${stats['completedOrdersToday'] ?? 0}',
                icon: Icons.task_alt_rounded,
                color: AppColors.info,
                isDark: isDark,
              ),
              _statCard(
                title: 'تقييم العملاء',
                value: '${stats['customerSatisfaction'] ?? 4.9} ⭐',
                icon: Icons.star_rounded,
                color: AppColors.accent,
                isDark: isDark,
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Text(
            'حالة الكادر والأسطول',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.soup_kitchen_rounded, color: AppColors.primary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('طاقم المطبخ', style: TextStyle(fontSize: 12, color: AppColors.textHintLight)),
                          Text('${stats['totalStaff'] ?? 0} أعضاء', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delivery_dining_rounded, color: AppColors.secondary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('مناديب التوصيل', style: TextStyle(fontSize: 12, color: AppColors.textHintLight)),
                          Text('${stats['activeDrivers'] ?? 0} متصلين', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // 2. USERS & ROLES TAB
  // ══════════════════════════════════════════════════════════════════
  Widget _buildUsersTab(BuildContext context, AdminLoaded state, bool isDark) {
    final filteredUsers = state.filteredUsers;

    return Column(
      children: [
        // Search & Filter Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
          child: Column(
            children: [
              AppTextField(
                controller: _searchController,
                hint: 'بحث بالاسم، البريد أو الهاتف...',
                prefixIcon: Icons.search,
                suffix: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          context.read<AdminCubit>().searchUsers('');
                        },
                      )
                    : null,
                onChanged: (val) => context.read<AdminCubit>().searchUsers(val),
              ),
              const SizedBox(height: 10),

              // Role Filter Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _roleFilterChip(
                      context: context,
                      label: 'الكل (${state.users.length})',
                      isSelected: state.selectedRoleFilter == null,
                      onTap: () => context.read<AdminCubit>().filterByRole(null),
                    ),
                    const SizedBox(width: 8),
                    ...UserRole.values.map((role) {
                      final count = state.users.where((u) => u.role == role).length;
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _roleFilterChip(
                          context: context,
                          label: '${role.arabicName} ($count)',
                          isSelected: state.selectedRoleFilter == role,
                          onTap: () => context.read<AdminCubit>().filterByRole(role),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Users List
        Expanded(
          child: filteredUsers.isEmpty
              ? const AppEmptyState(
                  title: 'لا يوجد مستخدمين بهذا الفلتر',
                  subtitle: 'جرّب البحث باسم آخر أو إزالة الفلتر المحدد',
                  icon: Icons.person_search_rounded,
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    return FadeInUp(
                      duration: const Duration(milliseconds: 250),
                      child: _userCard(context, user, isDark),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _roleFilterChip({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textSecondaryLight,
          ),
        ),
      ),
    );
  }

  Widget _userCard(BuildContext context, UserEntity user, bool isDark) {
    Color roleColor;
    switch (user.role) {
      case UserRole.superAdmin:
        roleColor = Colors.purple;
        break;
      case UserRole.restaurantManager:
        roleColor = AppColors.secondary;
        break;
      case UserRole.kitchenStaff:
        roleColor = AppColors.info;
        break;
      case UserRole.driver:
        roleColor = AppColors.warning;
        break;
      case UserRole.customer:
        roleColor = AppColors.success;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          // Avatar with initials
          CircleAvatar(
            radius: 24,
            backgroundColor: roleColor.withValues(alpha: 0.15),
            child: Text(
              user.fullName.isNotEmpty ? user.fullName[0] : 'U',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: roleColor,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.fullName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: roleColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        user.role.arabicName,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: roleColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                if (user.phone != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    user.phone!,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Actions
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (val) {
              if (val == 'role') {
                _showChangeRoleSheet(context, user);
              } else if (val == 'delete') {
                _confirmDeleteUser(context, user);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'role',
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, size: 18, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('تغيير الصلاحية / الدور'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                    SizedBox(width: 8),
                    Text('حذف المستخدم', style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // 3. SETTINGS & APP CONFIG TAB
  // ══════════════════════════════════════════════════════════════════
  Widget _buildSettingsTab(BuildContext context, AdminLoaded state, bool isDark) {
    final settings = state.settings;
    final isOpen = settings['isOpen'] as bool? ?? true;
    final vatEnabled = settings['vatEnabled'] as bool? ?? true;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Restaurant info tile
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.storefront_rounded, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('معلومات المطعم', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const Divider(height: 20),
                _infoRow('اسم المطعم', settings['restaurantName']?.toString() ?? '', isDark),
                const SizedBox(height: 8),
                _infoRow('الهاتف الموحد', settings['restaurantPhone']?.toString() ?? '', isDark),
                const SizedBox(height: 8),
                _infoRow('العنوان والفرع', settings['restaurantAddress']?.toString() ?? '', isDark),
                const SizedBox(height: 8),
                _infoRow('أوقات العمل', settings['workingHours']?.toString() ?? '', isDark),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Operational Status Toggle
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (isOpen ? AppColors.success : AppColors.error).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isOpen ? Icons.door_front_door_rounded : Icons.door_sliding_outlined,
                    color: isOpen ? AppColors.success : AppColors.error,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'استقبال الطلبات (المطعم مفتوح)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        isOpen ? 'المطعم يستقبل الطلبات الحالية للعملاء' : 'المطعم مغلق مؤقتاً',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: isOpen,
                  activeThumbColor: AppColors.success,
                  onChanged: (val) {
                    context.read<AdminCubit>().updateSettings({'isOpen': val});
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Financial Settings
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.receipt_rounded, color: AppColors.secondary),
                    SizedBox(width: 8),
                    Text('الضرائب والتوصيل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('تفعيل ضريبة القيمة المضافة (15% VAT)'),
                    Switch(
                      value: vatEnabled,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) {
                        context.read<AdminCubit>().updateSettings({'vatEnabled': val});
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _infoRow('رسوم التوصيل الافتراضية', '${settings['deliveryFee'] ?? 15} ر.س', isDark),
                const SizedBox(height: 8),
                _infoRow('الحد الأدنى للتوصيل المجاني', '${settings['minOrderForFreeDelivery'] ?? 120} ر.س', isDark),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Localization & Appearance
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.translate_rounded, color: AppColors.info),
                    SizedBox(width: 8),
                    Text('اللغة والمظهر', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('لغة التطبيق'),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => context.read<LocaleCubit>().changeLocale('ar'),
                          child: const Text('العربية 🇸🇦', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        TextButton(
                          onPressed: () => context.read<LocaleCubit>().changeLocale('en'),
                          child: const Text('English 🇺🇸'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الوضع الداكن (Dark Mode)'),
                    Switch(
                      value: isDark,
                      activeThumbColor: AppColors.accent,
                      onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Advanced Management Navigation Cards
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tune_rounded, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('إدارة وحدات المنصة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const Divider(height: 20),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: const Icon(Icons.store_mall_directory_rounded, color: AppColors.primary),
                  ),
                  title: const Text('إدارة المطاعم والفروع (واحد / متعدد)'),
                  subtitle: const Text('إعداد الفروع، نطاق التوصيل ونسب العمولات'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AdminRestaurantManagementScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Colors.purple.withValues(alpha: 0.12),
                    child: const Icon(Icons.manage_accounts_rounded, color: Colors.purple),
                  ),
                  title: const Text('إدارة المستخدمين والأدوار الشاملة (CRUD)'),
                  subtitle: const Text('التحكم في حسابات العملاء، المدراء والمناديب'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AdminSystemUsersScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String val, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
        ),
        Text(
          val,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // DIALOGS & ACTIONS
  // ══════════════════════════════════════════════════════════════════
  void _showChangeRoleSheet(BuildContext context, UserEntity user) {
    final cubit = context.read<AdminCubit>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تغيير صلاحية: ${user.fullName}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...UserRole.values.map((role) {
                  final isSelected = user.role == role;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(role.arabicName, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    leading: Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: isSelected ? AppColors.primary : null,
                    ),
                    onTap: () {
                      cubit.updateUserRole(user.id, role);
                      Navigator.pop(bottomSheetCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('تم تحديث دور "${user.fullName}" إلى ${role.arabicName}'),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddUserDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passwordCtrl = TextEditingController(text: '123456');
    UserRole selectedRole = UserRole.kitchenStaff;
    bool isLoading = false;
    final cubit = context.read<AdminCubit>();

    showDialog(
      context: context,
      barrierDismissible: !isLoading,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('إضافة مستخدم جديد'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppTextField(
                      controller: nameCtrl,
                      hint: 'الاسم الكامل',
                      prefixIcon: Icons.person,
                    ),
                    const SizedBox(height: 10),
                    AppTextField(
                      controller: emailCtrl,
                      hint: 'البريد الإلكتروني',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email,
                    ),
                    const SizedBox(height: 10),
                    AppTextField(
                      controller: phoneCtrl,
                      hint: 'رقم الهاتف (+966)',
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone,
                    ),
                    const SizedBox(height: 10),
                    AppTextField(
                      controller: passwordCtrl,
                      hint: 'كلمة المرور (افتراضي: 123456)',
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<UserRole>(
                      initialValue: selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'الدور / الصلاحية',
                        border: OutlineInputBorder(),
                      ),
                      items: UserRole.values.map((r) {
                        return DropdownMenuItem(
                          value: r,
                          child: Text(r.arabicName),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedRole = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.pop(dialogCtx),
                  child: const Text('إلغاء'),
                ),
                AppButton(
                  text: isLoading ? 'جاري الإنشاء...' : 'إضافة',
                  isLoading: isLoading,
                  onPressed: () async {
                    if (nameCtrl.text.isNotEmpty && emailCtrl.text.isNotEmpty) {
                      setDialogState(() => isLoading = true);
                      final error = await cubit.addNewUser(
                        fullName: nameCtrl.text.trim(),
                        email: emailCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        role: selectedRole,
                        password: passwordCtrl.text.trim(),
                      );
                      setDialogState(() => isLoading = false);
                      if (dialogCtx.mounted) {
                        Navigator.pop(dialogCtx);
                      }
                      if (context.mounted) {
                        if (error != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(error),
                              backgroundColor: AppColors.error,
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 5),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم إنشاء وتخزين حساب المستخدم بنجاح في قاعدة البيانات 🎉'),
                              backgroundColor: AppColors.success,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('يرجى إدخال الاسم والبريد الإلكتروني'),
                          backgroundColor: AppColors.error,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteUser(BuildContext context, UserEntity user) {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف حساب "${user.fullName}" نهائياً من النظام؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('تراجع')),
          TextButton(
            onPressed: () {
              context.read<AdminCubit>().deleteUser(user.id);
              Navigator.pop(dCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم حذف المستخدم بنجاح'),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('حذف', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد تسجيل الخروج من لوحة تحكم المدير العام؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              Navigator.pop(dCtx);
              context.read<AuthCubit>().logout();
            },
            child: const Text('تسجيل الخروج', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
