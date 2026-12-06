import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/cart_item_entity.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addItem(CartItemEntity item) {
    // Check if identical item (same menuItem, same option, same addons, same special instructions) exists
    final existingIndex = state.items.indexWhere((existing) =>
        existing.menuItem.id == item.menuItem.id &&
        existing.selectedOption?.id == item.selectedOption?.id &&
        _areAddonsEqual(existing.selectedAddons, item.selectedAddons) &&
        existing.specialInstructions == item.specialInstructions);

    if (existingIndex >= 0) {
      final updatedList = List<CartItemEntity>.from(state.items);
      final currentItem = updatedList[existingIndex];
      updatedList[existingIndex] = currentItem.copyWith(
        quantity: currentItem.quantity + item.quantity,
      );
      emit(state.copyWith(items: updatedList));
    } else {
      emit(state.copyWith(items: [...state.items, item]));
    }
  }

  void updateQuantity(String cartItemId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(cartItemId);
      return;
    }

    final updated = state.items.map((item) {
      if (item.id == cartItemId) {
        return item.copyWith(quantity: newQuantity);
      }
      return item;
    }).toList();

    emit(state.copyWith(items: updated));
  }

  void removeItem(String cartItemId) {
    final updated = state.items.where((i) => i.id != cartItemId).toList();
    emit(state.copyWith(items: updated));
  }

  void clearCart() {
    emit(const CartState());
  }

  void applyPromoCode(String code) {
    // Example promo logic: "DISCOUNT20" -> 20 SAR off, "WELCOME" -> 15% off
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode == 'WELCOME10') {
      final discount = state.subtotal * 0.10;
      emit(state.copyWith(promoCode: cleanCode, discountAmount: discount));
    } else if (cleanCode == 'SAVE20') {
      emit(state.copyWith(promoCode: cleanCode, discountAmount: 20.0));
    } else {
      emit(state.copyWith(promoCode: null, discountAmount: 0.0));
    }
  }

  void removePromoCode() {
    emit(state.copyWith(promoCode: null, discountAmount: 0.0));
  }

  bool _areAddonsEqual(List<dynamic> a, List<dynamic> b) {
    if (a.length != b.length) return false;
    final aIds = a.map((e) => e.id).toSet();
    final bIds = b.map((e) => e.id).toSet();
    return aIds.length == bIds.length && aIds.containsAll(bIds);
  }
}
