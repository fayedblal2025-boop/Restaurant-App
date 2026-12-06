import 'package:equatable/equatable.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';
import '../../domain/entities/order_entity.dart';

abstract class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

class OrdersInitial extends OrdersState {
  const OrdersInitial();
}

class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

class OrdersLoaded extends OrdersState {
  final List<OrderEntity> orders;
  final OrderStatus? filterStatus;

  const OrdersLoaded({
    required this.orders,
    this.filterStatus,
  });

  List<OrderEntity> get filteredOrders {
    if (filterStatus == null) return orders;
    return orders.where((o) => o.status == filterStatus).toList();
  }

  // Helper counts for tabs
  int countForStatus(OrderStatus status) =>
      orders.where((o) => o.status == status).length;

  int get pendingCount => countForStatus(OrderStatus.pending);
  int get preparingCount => countForStatus(OrderStatus.preparing);
  int get readyCount => countForStatus(OrderStatus.ready);
  int get onTheWayCount => countForStatus(OrderStatus.onTheWay);
  int get deliveredCount => countForStatus(OrderStatus.delivered);

  OrdersLoaded copyWith({
    List<OrderEntity>? orders,
    OrderStatus? filterStatus,
  }) {
    return OrdersLoaded(
      orders: orders ?? this.orders,
      filterStatus: filterStatus ?? this.filterStatus,
    );
  }

  @override
  List<Object?> get props => [orders, filterStatus];
}

class OrderCreatedSuccess extends OrdersState {
  final OrderEntity order;
  const OrderCreatedSuccess(this.order);

  @override
  List<Object?> get props => [order];
}

class OrdersError extends OrdersState {
  final String message;
  const OrdersError(this.message);

  @override
  List<Object?> get props => [message];
}
