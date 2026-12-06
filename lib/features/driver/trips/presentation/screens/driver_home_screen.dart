import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/di/injection.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/core/widgets/app_error_widget.dart';
import 'package:restaurant_app/core/widgets/loading_indicator.dart';
import 'package:restaurant_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:restaurant_app/features/customer/orders/domain/entities/order_entity.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_cubit.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_state.dart';
import 'package:restaurant_app/shared/cubits/theme_cubit.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';
import 'package:restaurant_app/features/driver/navigation/presentation/screens/driver_navigation_screen.dart';
import 'package:restaurant_app/features/driver/status_update/presentation/screens/delivery_status_update_screen.dart';
import 'package:restaurant_app/features/driver/earnings/presentation/screens/driver_earnings_screen.dart';

/// الشاشة الرئيسية لتطبيق المندوب (Delivery Driver App)
class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<OrdersCubit>()
        ..loadOrders()
        ..startListeningToRealtimeOrders(),
      child: const _DriverHomeView(),
    );
  }
}

class _DriverHomeView extends StatefulWidget {
  const _DriverHomeView();

  @override
  State<_DriverHomeView> createState() => _DriverHomeViewState();
}

class _DriverHomeViewState extends State<_DriverHomeView> {
  int _currentNavIndex = 0;
  bool _isOnline = true;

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
                color: AppColors.secondary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.delivery_dining_rounded, color: AppColors.secondary, size: 22),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'بوابة كابتن التوصيل',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _isOnline ? AppColors.success : AppColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _isOnline ? 'متاح لاستقبال الطلبات' : 'غير متصل (استراحة)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _isOnline ? AppColors.success : AppColors.error,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Availability Switch in AppBar
          Switch(
            value: _isOnline,
            activeThumbColor: AppColors.success,
            onChanged: (val) {
              setState(() => _isOnline = val);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    val ? 'أنت الآن متاح لتلقي طلبات التوصيل 🚀' : 'تم تحويل حالتك إلى غير متصل ⏸️',
                  ),
                  backgroundColor: val ? AppColors.success : AppColors.textSecondaryDark,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? AppColors.accent : AppColors.primary,
            ),
            tooltip: 'المظهر',
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            tooltip: 'خروج',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state is OrdersLoading) {
            return const LoadingIndicator(message: 'جاري تحديث قائمة المشاوير المتاحة...');
          }

          if (state is OrdersError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<OrdersCubit>().loadOrders(),
            );
          }

          if (state is OrdersLoaded) {
            return IndexedStack(
              index: _currentNavIndex,
              children: [
                _buildTripsTab(context, state, isDark),
                _buildEarningsTab(context, state, isDark),
                _buildProfileTab(context, isDark),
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
          onTap: (idx) => setState(() => _currentNavIndex = idx),
          selectedItemColor: AppColors.secondary,
          unselectedItemColor: isDark ? AppColors.textHintDark : AppColors.textHintLight,
          backgroundColor: Colors.transparent,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.route_outlined),
              activeIcon: Icon(Icons.route_rounded),
              label: 'المشاوير والطلبات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet_rounded),
              label: 'الأرباح والمحفظة',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'الملف الشخصي',
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // 1. TRIPS & ACTIVE DELIVERIES TAB
  // ══════════════════════════════════════════════════════════════════
  Widget _buildTripsTab(BuildContext context, OrdersLoaded state, bool isDark) {
    if (!_isOnline) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.pause_circle_filled_rounded, size: 64, color: AppColors.error),
              ),
              const SizedBox(height: 20),
              const Text(
                'أنت الآن في وضع غير متصل',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'قم بتفعيل زر الاتصال بالأعلى لبدء استقبال رحلات التوصيل الجديدة وكسب الأرباح',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'الاتصال الآن واستقبال الطلبات',
                icon: Icons.flash_on_rounded,
                onPressed: () => setState(() => _isOnline = true),
              ),
            ],
          ),
        ),
      );
    }

    // Active trip: order with status onTheWay
    final activeOrders = state.orders.where((o) => o.status == OrderStatus.onTheWay).toList();
    // Ready for pickup: orders ready
    final readyOrders = state.orders.where((o) => o.status == OrderStatus.ready).toList();

    return RefreshIndicator(
      onRefresh: () async => context.read<OrdersCubit>().loadOrders(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // If active trip in progress
          if (activeOrders.isNotEmpty) ...[
            const Row(
              children: [
                Icon(Icons.directions_bike_rounded, color: AppColors.secondary, size: 22),
                SizedBox(width: 8),
                Text(
                  'الرحلة النشطة الحالية 🚀',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...activeOrders.map((order) => FadeInDown(
                  duration: const Duration(milliseconds: 300),
                  child: _buildActiveDeliveryCard(context, order, isDark),
                )),
            const SizedBox(height: 24),
          ],

          // Available Orders section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.local_shipping_rounded, color: AppColors.primary, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'طلبات جاهزة للتوصيل (${readyOrders.length})',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (readyOrders.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'تحديث لحظي 🟢',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.success),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          if (readyOrders.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Column(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, size: 48, color: AppColors.success),
                  const SizedBox(height: 12),
                  const Text(
                    'لا توجد طلبات معلقة حالياً',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'المطبخ يجهز طلبات جديدة وسيتم إشعارك فور جهوزيتها فوراً',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            )
          else
            ...readyOrders.map((order) => FadeInUp(
                  duration: const Duration(milliseconds: 300),
                  child: _buildAvailableOrderCard(context, order, isDark),
                )),
        ],
      ),
    );
  }

  /// بطاقة الرحلة النشطة (Active Trip Card with simulated map and route)
  Widget _buildActiveDeliveryCard(BuildContext context, OrderEntity order, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Simulated Map Navigation Visual ───
          Container(
            height: 140,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1B2A38), const Color(0xFF131D27)]
                    : [const Color(0xFFE2EFFD), const Color(0xFFD0E5FC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // Simulated Route Grid Lines
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.15,
                    child: CustomPaint(painter: _MapGridPainter()),
                  ),
                ),

                // Simulated Route Points
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Restaurant Point
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.primary,
                            child: Icon(Icons.restaurant, color: Colors.white, size: 18),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'المطعم',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      // Connecting Route line with animated driver
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.delivery_dining_rounded, color: AppColors.secondary, size: 28),
                                SizedBox(width: 4),
                                Text(
                                  '3.4 كم (12 دقيقة)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 4,
                              margin: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: AppColors.secondary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Customer Point
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.success,
                            child: Icon(Icons.person_pin_circle_rounded, color: Colors.white, size: 22),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'العميل',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // GPS Badge
                Positioned(
                  top: 10,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.navigation_rounded, color: Colors.white, size: 12),
                        SizedBox(width: 4),
                        Text('الملاحة نشطة', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ─── Order & Customer Information ───
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.orderNumber.isNotEmpty ? order.orderNumber : '#${order.id.substring(0, 6)}',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'في طريق التوصيل 🛵',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.secondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Customer Name & Address
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        order.deliveryAddress.isNotEmpty ? order.deliveryAddress : 'حي الصحافة، شارع العليا، الرياض',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 18, color: AppColors.textHintLight),
                    const SizedBox(width: 6),
                    Text(
                      'العميل: ${order.customerName.isNotEmpty ? order.customerName : "أحمد العمري"}',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Items summary
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : AppColors.inputFillLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'محتويات الطلب (${order.items.length} أصناف)',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'تحصيل: ${order.total.toStringAsFixed(2)} ر.س',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Contact shortcuts
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.phone, size: 16),
                        label: const Text('اتصال بالعميل'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.success,
                          side: const BorderSide(color: AppColors.success),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('جاري الاتصال برقم العميل... 📞'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.map_outlined, size: 16),
                        label: const Text('الملاحة الحية'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DriverNavigationScreen(
                                orderId: order.orderNumber.isNotEmpty ? order.orderNumber : order.id,
                                customerName: order.customerName.isNotEmpty ? order.customerName : 'سارة محمد',
                                deliveryAddress: order.deliveryAddress.isNotEmpty ? order.deliveryAddress : 'حي الصحافة، شارع العليا، الرياض',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Delivery Status Action Button
                AppButton(
                  text: 'متابعة مسار وتسليم الطلب 🛵',
                  icon: Icons.alt_route_rounded,
                  onPressed: () async {
                    final res = await Navigator.of(context).push<OrderStatus>(
                      MaterialPageRoute(
                        builder: (_) => DeliveryStatusUpdateScreen(
                          orderId: order.id,
                          orderNumber: order.orderNumber.isNotEmpty ? order.orderNumber : '#${order.id.substring(0, 6)}',
                          currentStatus: order.status,
                          orderTotal: order.total,
                        ),
                      ),
                    );
                    if (res == OrderStatus.delivered && context.mounted) {
                      _confirmDeliveryCompleted(context, order);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// بطاقة الطلب الجاهز للاستلام (Ready Order Card for pickup)
  Widget _buildAvailableOrderCard(BuildContext context, OrderEntity order, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order.orderNumber.isNotEmpty ? order.orderNumber : '#${order.id.substring(0, 6)}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.orderReady.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'جاهز للاستلام بالمطعم 📦',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.orderReady),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Address & Distance
          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.primary, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  order.deliveryAddress.isNotEmpty ? order.deliveryAddress : 'حي الصحافة، شارع العليا، الرياض',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.near_me_outlined, size: 16, color: AppColors.textHintLight),
              const SizedBox(width: 6),
              Text(
                'المسافة المقدرة: ~3.5 كم • رسوم التوصيل: +18.00 ر.س',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Accept Trip Button
          AppButton(
            text: 'قبول الطلب والتوجه للاستلام 🚀',
            icon: Icons.delivery_dining,
            onPressed: () {
              context.read<OrdersCubit>().updateOrderStatus(order.id, OrderStatus.onTheWay);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم قبول الطلب ${order.orderNumber}! توجه للمطعم للاستلام 🛵'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // 2. EARNINGS & WALLET TAB
  // ══════════════════════════════════════════════════════════════════
  Widget _buildEarningsTab(BuildContext context, OrdersLoaded state, bool isDark) {
    final deliveredOrders = state.orders.where((o) => o.status == OrderStatus.delivered).toList();
    final tripsCount = deliveredOrders.isNotEmpty ? deliveredOrders.length : 8; // fallback demo count
    final totalEarnings = (tripsCount * 18.0) + 25.0; // 18 SAR per trip + tips

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main Balance Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.25),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('أرباح اليوم الصافية', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 24),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${totalEarnings.toStringAsFixed(2)} ر.س',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _balanceSubItem('المشاوير المكتملة', '$tripsCount مشوار'),
                    _balanceSubItem('ساعات العمل', '4.5 ساعة'),
                    _balanceSubItem('إكراميات (Tips)', '25.00 ر.س'),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1B5E20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.account_balance_wallet_rounded, size: 18),
                    label: const Text(
                      'عرض تفاصيل المحفظة وسحب الأرباح للبنك 🏦',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DriverEarningsScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Performance Badges
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.star_rounded, color: AppColors.accent, size: 28),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('التقييم العام', style: TextStyle(fontSize: 11, color: AppColors.textHintLight)),
                          Text('4.96 ⭐', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.speed_rounded, color: AppColors.info, size: 28),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('معدل الالتزام', style: TextStyle(fontSize: 11, color: AppColors.textHintLight)),
                          Text('99.2%', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Trips List
          const Text(
            'سجل المشاوير المكتملة مؤخراً',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          ...List.generate(
            tripsCount > 5 ? 5 : tripsCount,
            (idx) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Color(0x1A2E7D32),
                    child: Icon(Icons.check, color: AppColors.success, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('طلب #${1040 - idx}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(
                          'حي الصحافة • توصيل ناجح',
                          style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                        ),
                      ],
                    ),
                  ),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '+18.00 ر.س',
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.success, fontSize: 14),
                      ),
                      Text('منذ ساعتين', style: TextStyle(fontSize: 11, color: AppColors.textHintLight)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceSubItem(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 2),
        Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // 3. DRIVER PROFILE TAB
  // ══════════════════════════════════════════════════════════════════
  Widget _buildProfileTab(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Avatar Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.secondary,
                  child: Icon(Icons.person, color: Colors.white, size: 48),
                ),
                const SizedBox(height: 12),
                const Text(
                  'سعد القحطاني',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'كابتن توصيل معتمد • الرياض',
                  style: TextStyle(fontSize: 13, color: AppColors.secondary),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_rounded, color: AppColors.success, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'الحساب والوثائق موثقة بالكامل',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.success),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Vehicle Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.two_wheeler_rounded, color: AppColors.secondary),
                    SizedBox(width: 8),
                    Text('بيانات المركبة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const Divider(height: 20),
                _driverInfoRow('نوع المركبة', 'دراجة نارية (Honda 2024)', isDark),
                const SizedBox(height: 8),
                _driverInfoRow('رقم اللوحة', 'أ ب ج 4455', isDark),
                const SizedBox(height: 8),
                _driverInfoRow('رخصة القيادة', 'سارية المفعول حتى 2028', isDark),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Logout
          AppButton(
            text: 'تسجيل الخروج من الحساب',
            icon: Icons.logout_rounded,
            variant: AppButtonVariant.danger,
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }

  Widget _driverInfoRow(String title, String val, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
        ),
        Text(val, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _confirmDeliveryCompleted(BuildContext context, OrderEntity order) {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('تأكيد تسليم الطلب'),
        content: Text('هل قمت بتسليم الطلب ${order.orderNumber} للعميل واستلام المبلغ إن كان نقداً؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('تراجع')),
          AppButton(
            text: 'نعم، تم التسليم بنجاح ✅',
            onPressed: () {
              Navigator.pop(dCtx);
              context.read<OrdersCubit>().updateOrderStatus(order.id, OrderStatus.delivered);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('أحسنت! تم إكمال الطلب بنجاح وإيداع 18 ر.س في محفظتك 🎉'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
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
        content: const Text('هل تريد تسجيل الخروج وإنهاء الوردية؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              Navigator.pop(dCtx);
              context.read<AuthCubit>().logout();
            },
            child: const Text('خروج', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for simulated GPS map grid lines
class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blueGrey
      ..strokeWidth = 1.0;

    for (double i = 0; i < size.width; i += 24) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 24) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
