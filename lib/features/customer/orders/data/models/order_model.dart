import 'package:restaurant_app/shared/enums/order_status.dart';
import '../../domain/entities/order_entity.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.id,
    required super.menuItemId,
    required super.name,
    required super.quantity,
    required super.unitPrice,
    required super.totalPrice,
    super.selectedOptionName,
    super.selectedAddonsNames,
    super.specialInstructions,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as String? ?? '',
      menuItemId: json['menu_item_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0.0,
      selectedOptionName:
          (json['selected_option'] ?? json['selected_option_name']) as String?,
      selectedAddonsNames:
          ((json['selected_addons'] ?? json['selected_addons_names']) as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [],
      specialInstructions: json['special_instructions'] as String?,
    );
  }

  factory OrderItemModel.fromEntity(OrderItemEntity entity) {
    return OrderItemModel(
      id: entity.id,
      menuItemId: entity.menuItemId,
      name: entity.name,
      quantity: entity.quantity,
      unitPrice: entity.unitPrice,
      totalPrice: entity.totalPrice,
      selectedOptionName: entity.selectedOptionName,
      selectedAddonsNames: entity.selectedAddonsNames,
      specialInstructions: entity.specialInstructions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'menu_item_id': menuItemId,
      'name': name,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      if (selectedOptionName != null) 'selected_option_name': selectedOptionName,
      'selected_addons_names': selectedAddonsNames,
      if (specialInstructions != null)
        'special_instructions': specialInstructions,
    };
  }
}

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.orderNumber,
    required super.customerId,
    required super.customerName,
    super.customerPhone,
    required super.deliveryAddress,
    required super.items,
    required super.status,
    required super.subtotal,
    super.deliveryFee,
    super.tax,
    required super.total,
    super.paymentMethod,
    super.paymentStatus,
    super.driverId,
    super.driverName,
    super.driverPhone,
    super.estimatedDeliveryMinutes,
    required super.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      orderNumber: json['order_number'] as String? ?? '',
      customerId: json['customer_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? 'عميل',
      customerPhone: json['customer_phone'] as String?,
      deliveryAddress: json['delivery_address'] as String? ?? '',
      items: ((json['order_items'] ?? json['items']) as List<dynamic>?)
              ?.map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      status: OrderStatus.fromString(json['status'] as String? ?? 'pending'),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 10.0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: json['payment_method'] as String? ?? 'cash',
      paymentStatus: json['payment_status'] as String? ?? 'pending',
      driverId: json['driver_id'] as String?,
      driverName: json['driver_name'] as String?,
      driverPhone: json['driver_phone'] as String?,
      estimatedDeliveryMinutes:
          (json['estimated_delivery_minutes'] as num?)?.toInt() ?? 30,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  factory OrderModel.fromEntity(OrderEntity entity) {
    return OrderModel(
      id: entity.id,
      orderNumber: entity.orderNumber,
      customerId: entity.customerId,
      customerName: entity.customerName,
      customerPhone: entity.customerPhone,
      deliveryAddress: entity.deliveryAddress,
      items: entity.items,
      status: entity.status,
      subtotal: entity.subtotal,
      deliveryFee: entity.deliveryFee,
      tax: entity.tax,
      total: entity.total,
      paymentMethod: entity.paymentMethod,
      paymentStatus: entity.paymentStatus,
      driverId: entity.driverId,
      driverName: entity.driverName,
      driverPhone: entity.driverPhone,
      estimatedDeliveryMinutes: entity.estimatedDeliveryMinutes,
      createdAt: entity.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'customer_id': customerId,
      'customer_name': customerName,
      if (customerPhone != null) 'customer_phone': customerPhone,
      'delivery_address': deliveryAddress,
      'items': items
          .map((item) => OrderItemModel.fromEntity(item).toJson())
          .toList(),
      'status': status.value,
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'tax': tax,
      'total': total,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      if (driverId != null) 'driver_id': driverId,
      if (driverName != null) 'driver_name': driverName,
      if (driverPhone != null) 'driver_phone': driverPhone,
      'estimated_delivery_minutes': estimatedDeliveryMinutes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// JSON map for Supabase orders table (excludes items column which belongs in order_items)
  Map<String, dynamic> toSupabaseJson() {
    final isCustomerUuid = customerId.isNotEmpty &&
        RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')
            .hasMatch(customerId);

    final isDriverUuid = driverId != null &&
        RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')
            .hasMatch(driverId!);

    return {
      'id': id,
      'order_number': orderNumber,
      'customer_id': isCustomerUuid ? customerId : null,
      'customer_name': customerName,
      if (customerPhone != null) 'customer_phone': customerPhone,
      'delivery_address': deliveryAddress,
      'status': status.value,
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'tax': tax,
      'total': total,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'driver_id': isDriverUuid ? driverId : null,
      if (driverName != null) 'driver_name': driverName,
      if (driverPhone != null) 'driver_phone': driverPhone,
      'estimated_delivery_minutes': estimatedDeliveryMinutes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  OrderModel copyWith({
    String? id,
    String? orderNumber,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? deliveryAddress,
    List<OrderItemEntity>? items,
    OrderStatus? status,
    double? subtotal,
    double? deliveryFee,
    double? tax,
    double? total,
    String? paymentMethod,
    String? paymentStatus,
    String? driverId,
    String? driverName,
    String? driverPhone,
    int? estimatedDeliveryMinutes,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      items: items ?? this.items,
      status: status ?? this.status,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      driverId: driverId ?? this.driverId,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      estimatedDeliveryMinutes:
          estimatedDeliveryMinutes ?? this.estimatedDeliveryMinutes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
