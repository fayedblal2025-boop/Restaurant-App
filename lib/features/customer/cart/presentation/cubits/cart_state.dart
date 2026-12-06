import 'package:equatable/equatable.dart';
import '../../domain/entities/cart_item_entity.dart';

class CartState extends Equatable {
  final List<CartItemEntity> items;
  final String? promoCode;
  final double discountAmount;
  final double deliveryFee;
  final double taxRate; // e.g. 0.15 for 15% VAT

  const CartState({
    this.items = const [],
    this.promoCode,
    this.discountAmount = 0.0,
    this.deliveryFee = 10.0,
    this.taxRate = 0.15,
  });

  int get totalQuantity => items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);

  double get calculatedDeliveryFee {
    if (items.isEmpty) return 0.0;
    if (subtotal >= 100.0) return 0.0; // Free delivery for orders over 100
    return deliveryFee;
  }

  double get calculatedTax => (subtotal - discountAmount > 0) ? (subtotal - discountAmount) * taxRate : 0.0;

  double get total {
    if (items.isEmpty) return 0.0;
    final total = subtotal - discountAmount + calculatedDeliveryFee + calculatedTax;
    return total > 0 ? total : 0.0;
  }

  CartState copyWith({
    List<CartItemEntity>? items,
    String? promoCode,
    double? discountAmount,
    double? deliveryFee,
    double? taxRate,
  }) {
    return CartState(
      items: items ?? this.items,
      promoCode: promoCode ?? this.promoCode,
      discountAmount: discountAmount ?? this.discountAmount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      taxRate: taxRate ?? this.taxRate,
    );
  }

  @override
  List<Object?> get props => [
        items,
        promoCode,
        discountAmount,
        deliveryFee,
        taxRate,
      ];
}
