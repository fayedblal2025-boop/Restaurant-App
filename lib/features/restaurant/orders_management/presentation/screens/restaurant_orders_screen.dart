import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_empty_state.dart';
import 'package:restaurant_app/core/widgets/app_error_widget.dart';
import 'package:restaurant_app/core/widgets/loading_indicator.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';
import 'package:restaurant_app/features/customer/orders/domain/entities/order_entity.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_cubit.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_state.dart';

class RestaurantOrdersScreen extends StatefulWidget {
  const RestaurantOrdersScreen({super.key});

  @override
  State<RestaurantOrdersScreen> createState() => _RestaurantOrdersScreenState();
}

class _RestaurantOrdersScreenState extends State<RestaurantOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<OrderStatus?> _tabs = [
    null, // All
    OrderStatus.pending,
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.onTheWay,
    OrderStatus.delivered,
  ];

  final List<String> _tabTitles = [
    'الكل',
    'جديدة',
    'يُحضّر',
    'جاهز',
    'في الطريق',
    'مكتمل',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    context.read<OrdersCubit>().loadOrders();
    context.read<OrdersCubit>().startListeningToRealtimeOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'إدارة الطلبات المباشرة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.primary,
          unselectedLabelColor: isDark ? Colors.white60 : Colors.black54,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: List.generate(_tabs.length, (index) {
            return Tab(text: _tabTitles[index]);
          }),
        ),
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state is OrdersLoading) {
            return const LoadingIndicator(message: 'جاري تحميل الطلبات...');
          }

          if (state is OrdersError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<OrdersCubit>().loadOrders(),
            );
          }

          if (state is OrdersLoaded) {
            return TabBarView(
              controller: _tabController,
              children: _tabs.map((status) {
                final orders = status == null
                    ? state.orders
                    : state.orders.where((o) => o.status == status).toList();

                if (orders.isEmpty) {
                  return AppEmptyState(
                    title: 'لا توجد طلبات في هذه الحالة',
                    subtitle: 'الطلبات الجديدة ستظهر هنا تلقائياً ولحظياً',
                    icon: Icons.receipt_long_outlined,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return FadeInUp(
                      duration: const Duration(milliseconds: 250),
                      delay: Duration(milliseconds: (index % 5) * 30),
                      child: _RestaurantOrderCard(order: order),
                    );
                  },
                );
              }).toList(),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _RestaurantOrderCard extends StatelessWidget {
  final OrderEntity order;

  const _RestaurantOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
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
          // ─── Header: Order ID & Status Badge ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.receipt_rounded,
                        color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber.isNotEmpty ? order.orderNumber : '#${order.id.substring(0, 6)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              _statusBadge(order.status),
            ],
          ),

          const Divider(height: 20),

          // ─── Customer Details ───
          Row(
            children: [
              const Icon(Icons.person_outline_rounded, size: 16, color: AppColors.secondary),
              const SizedBox(width: 6),
              Text(
                order.customerName,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              if (order.customerPhone != null) ...[
                const SizedBox(width: 12),
                const Icon(Icons.phone_outlined, size: 16, color: AppColors.info),
                const SizedBox(width: 4),
                Text(
                  order.customerPhone!,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  order.deliveryAddress.isNotEmpty ? order.deliveryAddress : 'التوصيل للعنوان المسجل',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ─── Order Items List ───
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.inputFillLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: order.items.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${item.quantity}x',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Text(
                        '${item.totalPrice.toStringAsFixed(2)} ر.س',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          // ─── Total & Action Buttons ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('المجموع الكلي', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  Text(
                    '${order.total.toStringAsFixed(2)} ر.س',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              _buildActionButtons(context, order),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(OrderStatus status) {
    Color bg;
    Color text;
    String label = status.arabicName;

    switch (status) {
      case OrderStatus.pending:
        bg = AppColors.orderPending.withValues(alpha: 0.15);
        text = AppColors.orderPending;
        break;
      case OrderStatus.accepted:
        bg = AppColors.orderAccepted.withValues(alpha: 0.15);
        text = AppColors.orderAccepted;
        break;
      case OrderStatus.preparing:
        bg = AppColors.orderPreparing.withValues(alpha: 0.15);
        text = AppColors.orderPreparing;
        break;
      case OrderStatus.ready:
        bg = AppColors.orderReady.withValues(alpha: 0.15);
        text = AppColors.orderReady;
        break;
      case OrderStatus.onTheWay:
      case OrderStatus.pickedUp:
        bg = AppColors.orderOnTheWay.withValues(alpha: 0.15);
        text = AppColors.orderOnTheWay;
        break;
      case OrderStatus.delivered:
        bg = AppColors.orderDelivered.withValues(alpha: 0.15);
        text = AppColors.orderDelivered;
        break;
      default:
        bg = AppColors.error.withValues(alpha: 0.15);
        text = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: text, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, OrderEntity order) {
    final cubit = context.read<OrdersCubit>();

    switch (order.status) {
      case OrderStatus.pending:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: () => cubit.updateOrderStatus(order.id, OrderStatus.rejected),
              child: const Text('رفض'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              onPressed: () => cubit.updateOrderStatus(order.id, OrderStatus.accepted),
              child: const Text('قبول الطلب'),
            ),
          ],
        );

      case OrderStatus.accepted:
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: Colors.white,
          ),
          onPressed: () => cubit.updateOrderStatus(order.id, OrderStatus.preparing),
          child: const Text('بدء التحضير 👨‍🍳'),
        );

      case OrderStatus.preparing:
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orderReady,
            foregroundColor: Colors.white,
          ),
          onPressed: () => cubit.updateOrderStatus(order.id, OrderStatus.ready),
          child: const Text('جاهز للاستلام ✨'),
        );

      case OrderStatus.ready:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'بانتظار استلام المندوب 🛵',
            style: TextStyle(fontSize: 12, color: AppColors.info, fontWeight: FontWeight.bold),
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
