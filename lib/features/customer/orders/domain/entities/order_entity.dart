import 'package:equatable/equatable.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';

class OrderItemEntity extends Equatable {
  final String id;
  final String menuItemId;
  final String name;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? selectedOptionName;
  final List<String> selectedAddonsNames;
  final String? specialInstructions;

  const OrderItemEntity({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.selectedOptionName,
    this.selectedAddonsNames = const [],
    this.specialInstructions,
  });

  @override
  List<Object?> get props => [
        id,
        menuItemId,
        name,
        quantity,
        unitPrice,
        totalPrice,
        selectedOptionName,
        selectedAddonsNames,
        specialInstructions,
      ];
}

class OrderEntity extends Equatable {
  final String id;
  final String orderNumber;
  final String customerId;
  final String customerName;
  final String? customerPhone;
  final String deliveryAddress;
  final List<OrderItemEntity> items;
  final OrderStatus status;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  final double total;
  final String paymentMethod;
  final String paymentStatus;
  final String? driverId;
  final String? driverName;
  final String? driverPhone;
  final int estimatedDeliveryMinutes;
  final DateTime createdAt;

  const OrderEntity({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.customerName,
    this.customerPhone,
    required this.deliveryAddress,
    required this.items,
    required this.status,
    required this.subtotal,
    this.deliveryFee = 10.0,
    this.tax = 0.0,
    required this.total,
    this.paymentMethod = 'cash',
    this.paymentStatus = 'pending',
    this.driverId,
    this.driverName,
    this.driverPhone,
    this.estimatedDeliveryMinutes = 30,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        orderNumber,
        customerId,
        customerName,
        customerPhone,
        deliveryAddress,
        items,
        status,
        subtotal,
        deliveryFee,
        tax,
        total,
        paymentMethod,
        paymentStatus,
        driverId,
        driverName,
        driverPhone,
        estimatedDeliveryMinutes,
        createdAt,
      ];
}
