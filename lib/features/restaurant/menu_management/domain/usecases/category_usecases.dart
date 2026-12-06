import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:restaurant_app/core/error/failures.dart';
import 'package:restaurant_app/core/usecases/usecase.dart';
import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

class GetCategoriesParams {
  final String? restaurantId;
  const GetCategoriesParams({this.restaurantId});
}

class GetCategoriesUseCase implements UseCase<List<CategoryEntity>, GetCategoriesParams> {
  final CategoryRepository repository;
  GetCategoriesUseCase(this.repository);

  @override
  Future<Either<Failure, List<CategoryEntity>>> call(GetCategoriesParams params) {
    return repository.getCategories(restaurantId: params.restaurantId);
  }
}

class SaveCategoryParams {
  final CategoryEntity category;
  final File? imageFile;
  const SaveCategoryParams({required this.category, this.imageFile});
}

class AddCategoryUseCase implements UseCase<CategoryEntity, SaveCategoryParams> {
  final CategoryRepository repository;
  AddCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, CategoryEntity>> call(SaveCategoryParams params) {
    return repository.addCategory(params.category, imageFile: params.imageFile);
  }
}

class UpdateCategoryUseCase implements UseCase<CategoryEntity, SaveCategoryParams> {
  final CategoryRepository repository;
  UpdateCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, CategoryEntity>> call(SaveCategoryParams params) {
    return repository.updateCategory(params.category, imageFile: params.imageFile);
  }
}

class DeleteCategoryUseCase implements UseCase<void, String> {
  final CategoryRepository repository;
  DeleteCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.deleteCategory(params);
  }
}
