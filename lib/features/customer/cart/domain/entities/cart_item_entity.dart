import 'package:equatable/equatable.dart';
import 'package:restaurant_app/features/restaurant/menu_management/domain/entities/menu_item_entity.dart';

class CartItemEntity extends Equatable {
  final String id;
  final MenuItemEntity menuItem;
  final OptionChoiceEntity? selectedOption;
  final List<ItemAddonEntity> selectedAddons;
  final String? specialInstructions;
  final int quantity;

  const CartItemEntity({
    required this.id,
    required this.menuItem,
    this.selectedOption,
    this.selectedAddons = const [],
    this.specialInstructions,
    this.quantity = 1,
  });

  double get unitPrice {
    final basePrice = menuItem.discountedPrice ?? menuItem.price;
    final optionDelta = selectedOption?.priceDelta ?? 0.0;
    final addonsTotal = selectedAddons.fold<double>(
      0.0,
      (sum, addon) => sum + addon.price,
    );
    return basePrice + optionDelta + addonsTotal;
  }

  double get totalPrice => unitPrice * quantity;

  CartItemEntity copyWith({
    String? id,
    MenuItemEntity? menuItem,
    OptionChoiceEntity? selectedOption,
    List<ItemAddonEntity>? selectedAddons,
    String? specialInstructions,
    int? quantity,
  }) {
    return CartItemEntity(
      id: id ?? this.id,
      menuItem: menuItem ?? this.menuItem,
      selectedOption: selectedOption ?? this.selectedOption,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [
        id,
        menuItem,
        selectedOption,
        selectedAddons,
        specialInstructions,
        quantity,
      ];
}
