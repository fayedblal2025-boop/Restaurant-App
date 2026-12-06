import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:restaurant_app/core/error/failures.dart';
import '../entities/menu_item_entity.dart';

abstract class MenuRepository {
  Future<Either<Failure, List<MenuItemEntity>>> getMenuItems({
    String? restaurantId,
    String? categoryId,
    String? searchQuery,
  });
  Future<Either<Failure, MenuItemEntity>> getMenuItemById(String id);
  Future<Either<Failure, MenuItemEntity>> addMenuItem(MenuItemEntity item, {File? imageFile});
  Future<Either<Failure, MenuItemEntity>> updateMenuItem(MenuItemEntity item, {File? imageFile});
  Future<Either<Failure, void>> deleteMenuItem(String id);
  Future<Either<Failure, MenuItemEntity>> toggleAvailability(String id, bool isAvailable);
}
