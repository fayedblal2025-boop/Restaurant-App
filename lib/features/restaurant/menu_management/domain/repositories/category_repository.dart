import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:restaurant_app/core/error/failures.dart';
import '../entities/category_entity.dart';

abstract class CategoryRepository {
  Future<Either<Failure, List<CategoryEntity>>> getCategories({String? restaurantId});
  Future<Either<Failure, CategoryEntity>> addCategory(CategoryEntity category, {File? imageFile});
  Future<Either<Failure, CategoryEntity>> updateCategory(CategoryEntity category, {File? imageFile});
  Future<Either<Failure, void>> deleteCategory(String categoryId);
}
