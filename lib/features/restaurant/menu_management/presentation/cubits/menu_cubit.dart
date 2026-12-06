import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/menu_item_entity.dart';
import '../../domain/usecases/menu_usecases.dart';
import 'menu_state.dart';

class MenuCubit extends Cubit<MenuState> {
  final GetMenuItemsUseCase getMenuItemsUseCase;
  final AddMenuItemUseCase addMenuItemUseCase;
  final UpdateMenuItemUseCase updateMenuItemUseCase;
  final DeleteMenuItemUseCase deleteMenuItemUseCase;
  final ToggleItemAvailabilityUseCase toggleItemAvailabilityUseCase;

  List<MenuItemEntity> _allItems = [];

  MenuCubit({
    required this.getMenuItemsUseCase,
    required this.addMenuItemUseCase,
    required this.updateMenuItemUseCase,
    required this.deleteMenuItemUseCase,
    required this.toggleItemAvailabilityUseCase,
  }) : super(const MenuInitial());

  Future<void> loadMenuItems({
    String? restaurantId,
    String? categoryId,
  }) async {
    emit(const MenuLoading());
    final result = await getMenuItemsUseCase(
      GetMenuItemsParams(
        restaurantId: restaurantId,
        categoryId: categoryId,
      ),
    );
    result.fold(
      (failure) => emit(MenuError(failure.message)),
      (items) {
        _allItems = items;
        emit(MenuLoaded(items: items, activeCategoryId: categoryId));
      },
    );
  }

  void filterByCategory(String? categoryId) {
    if (state is MenuLoaded) {
      final current = state as MenuLoaded;
      emit(current.copyWith(activeCategoryId: categoryId));
    }
  }

  void search(String query) {
    if (state is MenuLoaded) {
      final current = state as MenuLoaded;
      emit(current.copyWith(searchQuery: query));
    }
  }

  Future<void> addMenuItem(MenuItemEntity item, {File? imageFile}) async {
    final result = await addMenuItemUseCase(
      SaveMenuItemParams(item: item, imageFile: imageFile),
    );
    result.fold(
      (failure) => emit(MenuError(failure.message)),
      (newItem) {
        _allItems = [newItem, ..._allItems];
        if (state is MenuLoaded) {
          final current = state as MenuLoaded;
          emit(current.copyWith(items: _allItems));
        } else {
          emit(MenuLoaded(items: _allItems));
        }
      },
    );
  }

  Future<void> updateMenuItem(MenuItemEntity item, {File? imageFile}) async {
    final result = await updateMenuItemUseCase(
      SaveMenuItemParams(item: item, imageFile: imageFile),
    );
    result.fold(
      (failure) => emit(MenuError(failure.message)),
      (updatedItem) {
        _allItems = _allItems
            .map((i) => i.id == updatedItem.id ? updatedItem : i)
            .toList();
        if (state is MenuLoaded) {
          final current = state as MenuLoaded;
          emit(current.copyWith(items: _allItems));
        } else {
          emit(MenuLoaded(items: _allItems));
        }
      },
    );
  }

  Future<void> deleteMenuItem(String id) async {
    final result = await deleteMenuItemUseCase(id);
    result.fold(
      (failure) => emit(MenuError(failure.message)),
      (_) {
        _allItems = _allItems.where((i) => i.id != id).toList();
        if (state is MenuLoaded) {
          final current = state as MenuLoaded;
          emit(current.copyWith(items: _allItems));
        } else {
          emit(MenuLoaded(items: _allItems));
        }
      },
    );
  }

  Future<void> toggleAvailability(String id, bool isAvailable) async {
    final result = await toggleItemAvailabilityUseCase(
      ToggleAvailabilityParams(id: id, isAvailable: isAvailable),
    );
    result.fold(
      (failure) => emit(MenuError(failure.message)),
      (updatedItem) {
        _allItems = _allItems
            .map((i) => i.id == updatedItem.id ? updatedItem : i)
            .toList();
        if (state is MenuLoaded) {
          final current = state as MenuLoaded;
          emit(current.copyWith(items: _allItems));
        } else {
          emit(MenuLoaded(items: _allItems));
        }
      },
    );
  }
}
