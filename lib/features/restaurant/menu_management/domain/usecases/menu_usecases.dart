import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:restaurant_app/core/error/failures.dart';
import 'package:restaurant_app/core/usecases/usecase.dart';
import '../entities/menu_item_entity.dart';
import '../repositories/menu_repository.dart';

class GetMenuItemsParams {
  final String? restaurantId;
  final String? categoryId;
  final String? searchQuery;

  const GetMenuItemsParams({
    this.restaurantId,
    this.categoryId,
    this.searchQuery,
  });
}

class GetMenuItemsUseCase implements UseCase<List<MenuItemEntity>, GetMenuItemsParams> {
  final MenuRepository repository;
  GetMenuItemsUseCase(this.repository);

  @override
  Future<Either<Failure, List<MenuItemEntity>>> call(GetMenuItemsParams params) {
    return repository.getMenuItems(
      restaurantId: params.restaurantId,
      categoryId: params.categoryId,
      searchQuery: params.searchQuery,
    );
  }
}

class SaveMenuItemParams {
  final MenuItemEntity item;
  final File? imageFile;

  const SaveMenuItemParams({
    required this.item,
    this.imageFile,
  });
}

class AddMenuItemUseCase implements UseCase<MenuItemEntity, SaveMenuItemParams> {
  final MenuRepository repository;
  AddMenuItemUseCase(this.repository);

  @override
  Future<Either<Failure, MenuItemEntity>> call(SaveMenuItemParams params) {
    return repository.addMenuItem(params.item, imageFile: params.imageFile);
  }
}

class UpdateMenuItemUseCase implements UseCase<MenuItemEntity, SaveMenuItemParams> {
  final MenuRepository repository;
  UpdateMenuItemUseCase(this.repository);

  @override
  Future<Either<Failure, MenuItemEntity>> call(SaveMenuItemParams params) {
    return repository.updateMenuItem(params.item, imageFile: params.imageFile);
  }
}

class DeleteMenuItemUseCase implements UseCase<void, String> {
  final MenuRepository repository;
  DeleteMenuItemUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.deleteMenuItem(params);
  }
}

class ToggleAvailabilityParams {
  final String id;
  final bool isAvailable;

  const ToggleAvailabilityParams({
    required this.id,
    required this.isAvailable,
  });
}

class ToggleItemAvailabilityUseCase
    implements UseCase<MenuItemEntity, ToggleAvailabilityParams> {
  final MenuRepository repository;
  ToggleItemAvailabilityUseCase(this.repository);

  @override
  Future<Either<Failure, MenuItemEntity>> call(ToggleAvailabilityParams params) {
    return repository.toggleAvailability(params.id, params.isAvailable);
  }
}
