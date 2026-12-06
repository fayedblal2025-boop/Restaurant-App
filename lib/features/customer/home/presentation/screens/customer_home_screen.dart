import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';
import 'package:restaurant_app/config/l10n/generated/app_localizations.dart';

import '../../../../../config/themes/app_colors.dart';
import '../../../../auth/presentation/cubits/auth_cubit.dart';
import '../../../../auth/presentation/cubits/auth_state.dart';
import 'package:restaurant_app/core/di/injection.dart';
import 'package:restaurant_app/features/customer/cart/presentation/cubits/cart_cubit.dart';
import 'package:restaurant_app/features/customer/cart/presentation/cubits/cart_state.dart';
import 'package:restaurant_app/features/customer/cart/presentation/screens/cart_screen.dart';
import 'package:restaurant_app/features/customer/menu/presentation/screens/customer_menu_tab.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_cubit.dart';
import 'package:restaurant_app/features/customer/orders/presentation/screens/customer_orders_screen.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/category_cubit.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/category_state.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/menu_cubit.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/menu_state.dart';
import 'package:restaurant_app/features/restaurant/menu_management/domain/entities/category_entity.dart';
import 'package:restaurant_app/features/restaurant/menu_management/domain/entities/menu_item_entity.dart';
import 'package:restaurant_app/features/customer/menu/presentation/screens/item_details_sheet.dart';
import 'package:restaurant_app/features/customer/payment/presentation/cubits/wallet_cubit.dart';
import 'package:restaurant_app/features/customer/payment/presentation/cubits/wallet_state.dart';
import 'package:restaurant_app/features/customer/payment/presentation/screens/wallet_screen.dart';
import 'package:restaurant_app/features/customer/loyalty/presentation/cubits/loyalty_cubit.dart';
import 'package:restaurant_app/features/customer/loyalty/presentation/screens/loyalty_screen.dart';
import 'package:restaurant_app/features/customer/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:restaurant_app/features/customer/notifications/presentation/screens/notifications_screen.dart';
import 'package:restaurant_app/features/customer/reviews/presentation/cubits/reviews_cubit.dart';
import 'package:restaurant_app/features/customer/reviews/presentation/screens/reviews_screen.dart';
import 'package:restaurant_app/shared/cubits/locale_cubit.dart';
import 'package:restaurant_app/shared/cubits/theme_cubit.dart';

/// الشاشة الرئيسية للعميل
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<OrdersCubit>()..loadOrders()..startListeningToRealtimeOrders(),
        ),
        BlocProvider(
          create: (_) => getIt<CategoryCubit>()..loadCategories(),
        ),
        BlocProvider(
          create: (_) => getIt<MenuCubit>()..loadMenuItems(),
        ),
      ],
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: SafeArea(
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  _buildHomePage(context, l10n, theme, isDark),
                  const CustomerMenuTab(),
                  const CartScreen(),
                  const CustomerOrdersScreen(),
                  MultiBlocProvider(
                    providers: [
                      BlocProvider.value(value: getIt<WalletCubit>()),
                      BlocProvider.value(value: getIt<LoyaltyCubit>()),
                    ],
                    child: _buildMorePage(context, isDark),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) => setState(() => _currentIndex = index),
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.home_rounded),
                    label: l10n.home,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.restaurant_menu_rounded),
                    label: l10n.menu,
                  ),
                  BottomNavigationBarItem(
                    icon: BlocBuilder<CartCubit, CartState>(
                      builder: (context, state) {
                        return Badge(
                          isLabelVisible: state.totalQuantity > 0,
                          label: Text('${state.totalQuantity}'),
                          backgroundColor: AppColors.primary,
                          child: const Icon(Icons.shopping_cart_rounded),
                        );
                      },
                    ),
                    label: l10n.cart,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.receipt_long_rounded),
                    label: l10n.orders,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.more_horiz_rounded),
                    label: l10n.more,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHomePage(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    bool isDark,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // ─── Header ───
          FadeInDown(
            duration: const Duration(milliseconds: 500),
            child: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final name = state is AuthAuthenticated
                    ? state.user.fullName
                    : '';
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '👋 مرحباً',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                          Text(
                            name,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Notification & Profile
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BlocProvider(
                              create: (_) => NotificationsCubit(),
                              child: const NotificationsScreen(),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.cardDark : AppColors.cardLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight,
                          ),
                        ),
                        child: const Icon(Icons.notifications_none_rounded),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => context.read<AuthCubit>().logout(),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // ─── Search Bar ───
          FadeInUp(
            duration: const Duration(milliseconds: 500),
            delay: const Duration(milliseconds: 100),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : AppColors.inputFillLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? AppColors.borderDark
                      : AppColors.borderLight.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: isDark
                        ? AppColors.textHintDark
                        : AppColors.textHintLight,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      onSubmitted: (query) {
                        if (query.trim().isNotEmpty) {
                          context.read<MenuCubit>().search(query.trim());
                          setState(() => _currentIndex = 1);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: l10n.searchMenu,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _currentIndex = 1),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 28),

          // ─── Promo Banner ───
          FadeInUp(
            duration: const Duration(milliseconds: 500),
            delay: const Duration(milliseconds: 200),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.warmGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '🔥 عرض خاص',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'خصم 30%\nعلى أول طلب لك!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () {
                      context.read<MenuCubit>().filterByCategory(null);
                      setState(() => _currentIndex = 1);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'اطلب الآن',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 28),

          // ─── Categories ───
          FadeInUp(
            duration: const Duration(milliseconds: 500),
            delay: const Duration(milliseconds: 300),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.categories,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.read<MenuCubit>().filterByCategory(null);
                    setState(() => _currentIndex = 1);
                  },
                  child: Text(l10n.allCategories),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            duration: const Duration(milliseconds: 500),
            delay: const Duration(milliseconds: 350),
            child: BlocBuilder<CategoryCubit, CategoryState>(
              builder: (context, catState) {
                if (catState is CategoryLoading) {
                  return const SizedBox(
                    height: 108,
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }

                final categories = catState is CategoryLoaded
                    ? catState.categories.where((c) => c.isActive).toList()
                    : <CategoryEntity>[];

                if (categories.isEmpty) {
                  return Container(
                    height: 90,
                    alignment: Alignment.center,
                    child: Text(
                      'لا توجد فئات متاحة حالياً',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  );
                }

                final menuState = context.watch<MenuCubit>().state;
                final activeCatId = menuState is MenuLoaded ? menuState.activeCategoryId : null;

                return SizedBox(
                  height: 112,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSelected = activeCatId == cat.id;

                      return _CategoryCard(
                        category: cat,
                        isSelected: isSelected,
                        isDark: isDark,
                        onTap: () {
                          context.read<MenuCubit>().filterByCategory(cat.id);
                          setState(() => _currentIndex = 1);
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 28),

          // ─── Popular Items ───
          FadeInUp(
            duration: const Duration(milliseconds: 500),
            delay: const Duration(milliseconds: 400),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.topItems,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.read<MenuCubit>().filterByCategory(null);
                    setState(() => _currentIndex = 1);
                  },
                  child: const Text('عرض الكل'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FadeInUp(
            duration: const Duration(milliseconds: 500),
            delay: const Duration(milliseconds: 450),
            child: BlocBuilder<MenuCubit, MenuState>(
              builder: (context, menuState) {
                if (menuState is MenuLoading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }

                List<MenuItemEntity> popularItems = [];
                if (menuState is MenuLoaded) {
                  final available = menuState.items.where((i) => i.isAvailable).toList();
                  final featured = available.where((i) => i.isFeatured).toList();
                  popularItems = (featured.isNotEmpty ? featured : available).take(5).toList();
                }

                if (popularItems.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    alignment: Alignment.center,
                    child: Text(
                      'لا توجد وجبات متاحة حالياً',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  );
                }

                return Column(
                  children: popularItems.map((item) {
                    return _PopularItemCard(
                      item: item,
                      isDark: isDark,
                      onTap: () => ItemDetailsSheet.show(context, item),
                    );
                  }).toList(),
                );
              },
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMorePage(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile & Tier Header Card
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              final user = authState is AuthAuthenticated ? authState.user : null;
              final name = user?.fullName ?? 'ضيف مميز';
              final email = user?.email ?? 'مرحباً بك في تطبيق المطعم';

              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 30,
                            backgroundColor: AppColors.accent,
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : 'U',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                email,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        BlocBuilder<LoyaltyCubit, LoyaltyState>(
                          builder: (context, loyaltyState) {
                            String tierLabel = 'فضي 🥈';
                            if (loyaltyState is LoyaltyLoaded) {
                              tierLabel = '${loyaltyState.loyalty.tier.nameAr} ${loyaltyState.loyalty.tier.icon}';
                            }
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                tierLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white24, height: 1),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        BlocBuilder<WalletCubit, WalletState>(
                          builder: (context, walletState) {
                            final balance = walletState is WalletLoaded
                                ? walletState.wallet.balance.toStringAsFixed(2)
                                : '175.50';
                            return InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BlocProvider.value(
                                      value: getIt<WalletCubit>(),
                                      child: const WalletScreen(),
                                    ),
                                  ),
                                );
                              },
                              child: Column(
                                children: [
                                  Text(
                                    '$balance ج.م',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'رصيد المحفظة 👛',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        Container(
                          height: 28,
                          width: 1,
                          color: Colors.white24,
                        ),
                        BlocBuilder<LoyaltyCubit, LoyaltyState>(
                          builder: (context, loyaltyState) {
                            final points = loyaltyState is LoyaltyLoaded
                                ? loyaltyState.loyalty.totalPoints
                                : 680;
                            return InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BlocProvider.value(
                                      value: getIt<LoyaltyCubit>(),
                                      child: const LoyaltyScreen(),
                                    ),
                                  ),
                                );
                              },
                              child: Column(
                                children: [
                                  Text(
                                    '$points نقطة',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'نقاط المكافآت 🎁',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          // Services & Features Section
          Text(
            'الخدمات والمزايا',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 12),

          _buildActionTile(
            context,
            icon: Icons.account_balance_wallet_rounded,
            iconColor: Colors.teal,
            title: 'محفظتي الرقمية',
            subtitle: 'إدارة الرصيد، الشحن السريع وسجل العمليات',
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: getIt<WalletCubit>(),
                    child: const WalletScreen(),
                  ),
                ),
              );
            },
          ),

          _buildActionTile(
            context,
            icon: Icons.card_giftcard_rounded,
            iconColor: Colors.amber.shade800,
            title: 'برنامج الولاء والمكافآت',
            subtitle: 'استبدل نقاطك بخصومات ووجبات مجانية',
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: getIt<LoyaltyCubit>(),
                    child: const LoyaltyScreen(),
                  ),
                ),
              );
            },
          ),

          _buildActionTile(
            context,
            icon: Icons.notifications_active_rounded,
            iconColor: AppColors.primary,
            title: 'مركز الإشعارات',
            subtitle: 'تحديثات الطلبات الفورية وأحدث العروض الحصرية',
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: getIt<NotificationsCubit>(),
                    child: const NotificationsScreen(),
                  ),
                ),
              );
            },
          ),

          _buildActionTile(
            context,
            icon: Icons.star_rate_rounded,
            iconColor: Colors.amber,
            title: 'تقييمات وآراء العملاء',
            subtitle: 'اطلع على تجارب العملاء وشاركنا رأيك',
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: getIt<ReviewsCubit>(),
                    child: const ReviewsScreen(),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // App Settings Section
          Text(
            'إعدادات التطبيق',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 12),

          // Theme switch
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              final isThemeDark = themeState.themeMode == ThemeMode.dark;
              return _buildSettingsTile(
                icon: isThemeDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                iconColor: Colors.purple,
                title: 'المظهر الداكن (Dark Mode)',
                subtitle: isThemeDark ? 'مفعل حالياً' : 'معطل حالياً',
                isDark: isDark,
                trailing: Switch.adaptive(
                  value: isThemeDark,
                  activeTrackColor: AppColors.primary,
                  onChanged: (_) {
                    context.read<ThemeCubit>().toggleTheme();
                  },
                ),
              );
            },
          ),

          // Language switch
          BlocBuilder<LocaleCubit, LocaleState>(
            builder: (context, localeState) {
              final isArabic = localeState.locale.languageCode == 'ar';
              return _buildSettingsTile(
                icon: Icons.language_rounded,
                iconColor: Colors.blue,
                title: 'لغة التطبيق',
                subtitle: isArabic ? 'العربية (Arabic)' : 'English',
                isDark: isDark,
                trailing: TextButton.icon(
                  onPressed: () {
                    context.read<LocaleCubit>().toggleLocale();
                  },
                  icon: const Icon(Icons.sync_rounded, size: 18),
                  label: Text(isArabic ? 'English' : 'عربي'),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // Logout
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.cardLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.error.withValues(alpha: 0.3),
              ),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.error,
                  size: 22,
                ),
              ),
              title: const Text(
                'تسجيل الخروج',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: const Text(
                'إنهاء الجلسة الحالية والعودة لصفحة الدخول',
                style: TextStyle(fontSize: 12),
              ),
              onTap: () => _confirmLogout(context),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              context.read<AuthCubit>().logout();
            },
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isDark,
    required Widget trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
        trailing: trailing,
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryEntity category;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  String _getCategoryEmoji(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('برجر') || lower.contains('burger')) return '🍔';
    if (lower.contains('بيتزا') || lower.contains('pizza')) return '🍕';
    if (lower.contains('دجاج') || lower.contains('chicken') || lower.contains('شاورما')) return '🍗';
    if (lower.contains('سلط') || lower.contains('salad')) return '🥗';
    if (lower.contains('مشروب') || lower.contains('عصير') || lower.contains('drink') || lower.contains('مياه')) return '🥤';
    if (lower.contains('حلو') || lower.contains('كيك') || lower.contains('dessert') || lower.contains('حلويات')) return '🍰';
    if (lower.contains('لحم') || lower.contains('مشاوي') || lower.contains('meat') || lower.contains('ستيك')) return '🥩';
    if (lower.contains('سمك') || lower.contains('بحري') || lower.contains('fish') || lower.contains('سي فود')) return '🐟';
    if (lower.contains('باستا') || lower.contains('معكرونة') || lower.contains('pasta')) return '🍝';
    return '🍽️';
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = category.imageUrl != null && category.imageUrl!.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 86,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary
                  : isDark
                      ? AppColors.cardDark
                      : AppColors.cardLight,
              borderRadius: BorderRadius.circular(18),
              border: isSelected
                  ? null
                  : Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      width: 1.2,
                    ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withValues(alpha: 0.2)
                        : (isDark ? Colors.white.withValues(alpha: 0.05) : AppColors.surfaceLight),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: hasImage
                        ? Image.network(
                            category.imageUrl!,
                            fit: BoxFit.cover,
                            width: 50,
                            height: 50,
                            errorBuilder: (context, error, stackTrace) => Center(
                              child: Text(
                                _getCategoryEmoji(category.name),
                                style: const TextStyle(fontSize: 26),
                              ),
                            ),
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const Center(
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              );
                            },
                          )
                        : Center(
                            child: Text(
                              _getCategoryEmoji(category.name),
                              style: const TextStyle(fontSize: 26),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PopularItemCard extends StatelessWidget {
  final MenuItemEntity item;
  final bool isDark;
  final VoidCallback onTap;

  const _PopularItemCard({
    required this.item,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = item.imageUrl != null && item.imageUrl!.trim().isNotEmpty;
    final displayPrice = item.discountedPrice ?? item.price;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      gradient: AppColors.warmGradient,
                    ),
                    child: hasImage
                        ? Image.network(
                            item.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Center(
                              child: Icon(
                                Icons.fastfood_rounded,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            },
                          )
                        : const Center(
                            child: Icon(
                              Icons.fastfood_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description.isNotEmpty
                            ? item.description
                            : 'وجبة مميزة ومجهزة بأشهى المكونات الطازجة',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.starFilled,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${displayPrice.toStringAsFixed(2)} ر.س',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                              if (item.discountedPrice != null)
                                Text(
                                  '${item.price.toStringAsFixed(2)} ر.س',
                                  style: TextStyle(
                                    fontSize: 11,
                                    decoration: TextDecoration.lineThrough,
                                    color: isDark
                                        ? AppColors.textHintDark
                                        : AppColors.textHintLight,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

