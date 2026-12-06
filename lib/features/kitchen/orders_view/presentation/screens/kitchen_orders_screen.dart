import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/di/injection.dart';
import 'package:restaurant_app/core/widgets/app_empty_state.dart';
import 'package:restaurant_app/core/widgets/app_error_widget.dart';
import 'package:restaurant_app/core/widgets/loading_indicator.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';
import 'package:restaurant_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:restaurant_app/features/customer/orders/domain/entities/order_entity.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_cubit.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_state.dart';

class KitchenOrdersScreen extends StatelessWidget {
  const KitchenOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrdersCubit>()
        ..loadOrders()
        ..startListeningToRealtimeOrders(),
      child: const _KitchenOrdersView(),
    );
  }
}

class _KitchenOrdersView extends StatelessWidget {
  const _KitchenOrdersView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'شاشة تحضير الطلبات (KDS) 👨‍🍳',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state is OrdersLoading) {
            return const LoadingIndicator(message: 'جاري جلب تذاكر المطبخ...');
          }

          if (state is OrdersError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<OrdersCubit>().loadOrders(),
            );
          }

          if (state is OrdersLoaded) {
            // Kitchen staff only cares about Accepted & Preparing tickets
            final kitchenOrders = state.orders.where((o) =>
                o.status == OrderStatus.accepted ||
                o.status == OrderStatus.preparing).toList();

            if (kitchenOrders.isEmpty) {
              return const AppEmptyState(
                title: 'المطبخ جاهز بالكامل! ✨',
                subtitle: 'لا توجد طلبات معلقة للتحضير حالياً. الطلبات الجديدة ستظهر فور قبولها.',
                icon: Icons.check_circle_outline_rounded,
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width > 700 ? 3 : 1,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: MediaQuery.of(context).size.width > 700 ? 0.85 : 1.3,
              ),
              itemCount: kitchenOrders.length,
              itemBuilder: (context, index) {
                final order = kitchenOrders[index];
                return FadeInUp(
                  duration: const Duration(milliseconds: 300),
                  delay: Duration(milliseconds: (index % 4) * 50),
                  child: _KitchenTicketCard(order: order),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _KitchenTicketCard extends StatelessWidget {
  final OrderEntity order;

  const _KitchenTicketCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPreparing = order.status == OrderStatus.preparing;

    final elapsedMinutes = DateTime.now().difference(order.createdAt).inMinutes;
    final isDelayed = elapsedMinutes > 20;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isPreparing
              ? AppColors.secondary
              : (isDelayed ? AppColors.error : (isDark ? AppColors.borderDark : AppColors.borderLight)),
          width: isPreparing ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isPreparing ? AppColors.secondary : Colors.black).withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Ticket Header: Order # & Elapsed Timer ───
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isPreparing
                  ? AppColors.secondary.withValues(alpha: 0.12)
                  : (isDark ? Colors.white10 : Colors.black12),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderNumber.isNotEmpty ? order.orderNumber : '#${order.id.substring(0, 6)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDelayed ? AppColors.error : AppColors.warning,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined, size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        'منذ $elapsedMinutes د',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ─── Items Checklist ───
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              itemCount: order.items.length,
              separatorBuilder: (context, index) => const Divider(height: 10),
              itemBuilder: (context, idx) {
                final item = order.items[idx];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (item.selectedOptionName != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '  • الحجم: ${item.selectedOptionName}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                    if (item.selectedAddonsNames.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        '  • إضافات: ${item.selectedAddonsNames.join("، ")}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                    if (item.specialInstructions != null) ...[
                      const SizedBox(height: 3),
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '⚠️ ملاحظة: ${item.specialInstructions}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondaryDark,
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),

          // ─── Kitchen Action Button ───
          Padding(
            padding: const EdgeInsets.all(12),
            child: order.status == OrderStatus.accepted
                ? ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.soup_kitchen_rounded),
                    label: const Text('بدء التحضير', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () {
                      context.read<OrdersCubit>().updateOrderStatus(order.id, OrderStatus.preparing);
                    },
                  )
                : ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('جاهز للتسليم 🔔', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () {
                      context.read<OrdersCubit>().updateOrderStatus(order.id, OrderStatus.ready);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
