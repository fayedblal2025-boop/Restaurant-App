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
import 'package:restaurant_app/features/customer/tracking/presentation/screens/live_order_tracking_screen.dart';

class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({super.key});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  @override
  void initState() {
    super.initState();
    context.read<OrdersCubit>().loadOrders();
    context.read<OrdersCubit>().startListeningToRealtimeOrders();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'طلباتي',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state is OrdersLoading) {
            return const LoadingIndicator(message: 'جاري جلب سجل طلباتك...');
          }

          if (state is OrdersError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<OrdersCubit>().loadOrders(),
            );
          }

          if (state is OrdersLoaded) {
            if (state.orders.isEmpty) {
              return const AppEmptyState(
                title: 'ليس لديك طلبات سابقة',
                subtitle: 'كل وجبة تطلبها ستتمكن من تتبعها هنا خطوة بخطوة',
                icon: Icons.receipt_long_rounded,
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: state.orders.length,
              itemBuilder: (context, index) {
                final order = state.orders[index];
                return FadeInUp(
                  duration: const Duration(milliseconds: 300),
                  delay: Duration(milliseconds: (index % 5) * 40),
                  child: _CustomerOrderCard(order: order),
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

class _CustomerOrderCard extends StatelessWidget {
  final OrderEntity order;

  const _CustomerOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isActive = order.status != OrderStatus.delivered &&
        order.status != OrderStatus.cancelled &&
        order.status != OrderStatus.rejected;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.4)
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: isActive ? 1.5 : 1,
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
          // ─── Header ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order.orderNumber.isNotEmpty ? order.orderNumber : '#${order.id.substring(0, 6)}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              _statusChip(order.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${order.createdAt.year}/${order.createdAt.month}/${order.createdAt.day} - ${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
            ),
          ),

          const Divider(height: 20),

          // ─── Timeline Stepper for Active Orders ───
          if (isActive) ...[
            _buildTimeline(order.status),
            const SizedBox(height: 16),
          ],

          // ─── Items Summary ───
          ...order.items.map((item) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Text(
                    '${item.quantity}x',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  Text(
                    '${item.totalPrice.toStringAsFixed(2)} ر.س',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }),

          const Divider(height: 18),

          // ─── Total ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'الإجمالي (${order.items.length} أصناف)',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              Text(
                '${order.total.toStringAsFixed(2)} ر.س',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          if (isActive) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.navigation_rounded, size: 16, color: Colors.white),
                label: const Text('تتبع المندوب ومسار الرحلة مباشرة 🗺️', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<OrdersCubit>(),
                        child: LiveOrderTrackingScreen(order: order),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusChip(OrderStatus status) {
    Color color;
    switch (status) {
      case OrderStatus.pending:
        color = AppColors.orderPending;
        break;
      case OrderStatus.accepted:
        color = AppColors.orderAccepted;
        break;
      case OrderStatus.preparing:
        color = AppColors.orderPreparing;
        break;
      case OrderStatus.ready:
        color = AppColors.orderReady;
        break;
      case OrderStatus.onTheWay:
      case OrderStatus.pickedUp:
        color = AppColors.orderOnTheWay;
        break;
      case OrderStatus.delivered:
        color = AppColors.orderDelivered;
        break;
      default:
        color = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.arabicName,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTimeline(OrderStatus current) {
    final steps = [
      {'status': OrderStatus.pending, 'label': 'تم الإرسال'},
      {'status': OrderStatus.preparing, 'label': 'يُحضّر'},
      {'status': OrderStatus.onTheWay, 'label': 'في الطريق'},
      {'status': OrderStatus.delivered, 'label': 'وصل'},
    ];

    int currentIndex = 0;
    if (current == OrderStatus.accepted || current == OrderStatus.pending) {
      currentIndex = 0;
    } else if (current == OrderStatus.preparing || current == OrderStatus.ready) {
      currentIndex = 1;
    } else if (current == OrderStatus.pickedUp || current == OrderStatus.onTheWay) {
      currentIndex = 2;
    } else if (current == OrderStatus.delivered) {
      currentIndex = 3;
    }

    return Row(
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          final stepBefore = index ~/ 2;
          final isCompleted = stepBefore < currentIndex;
          return Expanded(
            child: Container(
              height: 3,
              color: isCompleted ? AppColors.primary : Colors.grey.withValues(alpha: 0.3),
            ),
          );
        } else {
          final stepIndex = index ~/ 2;
          final isCompleted = stepIndex <= currentIndex;
          final isCurrent = stepIndex == currentIndex;

          return Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.primary : Colors.grey.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                  border: isCurrent
                      ? Border.all(color: AppColors.secondary, width: 2)
                      : null,
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : Text(
                          '${stepIndex + 1}',
                          style: const TextStyle(fontSize: 11, color: Colors.white),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                steps[stepIndex]['label'] as String,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  color: isCompleted ? AppColors.primary : Colors.grey,
                ),
              ),
            ],
          );
        }
      }),
    );
  }
}
