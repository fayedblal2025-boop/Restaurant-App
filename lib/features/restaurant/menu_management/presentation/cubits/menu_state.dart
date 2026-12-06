import 'package:equatable/equatable.dart';
import '../../domain/entities/menu_item_entity.dart';

abstract class MenuState extends Equatable {
  const MenuState();

  @override
  List<Object?> get props => [];
}

class MenuInitial extends MenuState {
  const MenuInitial();
}

class MenuLoading extends MenuState {
  const MenuLoading();
}

class MenuLoaded extends MenuState {
  final List<MenuItemEntity> items;
  final String? activeCategoryId;
  final String searchQuery;

  const MenuLoaded({
    required this.items,
    this.activeCategoryId,
    this.searchQuery = '',
  });

  List<MenuItemEntity> get filteredItems {
    var result = items;
    if (activeCategoryId != null && activeCategoryId!.isNotEmpty) {
      result = result.where((item) => item.categoryId == activeCategoryId).toList();
    }
    if (searchQuery.trim().isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result.where((item) =>
          item.name.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.tags.any((tag) => tag.toLowerCase().contains(query))).toList();
    }
    return result;
  }

  MenuLoaded copyWith({
    List<MenuItemEntity>? items,
    String? activeCategoryId,
    String? searchQuery,
  }) {
    return MenuLoaded(
      items: items ?? this.items,
      activeCategoryId: activeCategoryId ?? this.activeCategoryId,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [items, activeCategoryId, searchQuery];
}

class MenuOperationSuccess extends MenuState {
  final String message;
  const MenuOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class MenuError extends MenuState {
  final String message;
  const MenuError(this.message);

  @override
  List<Object?> get props => [message];
}
