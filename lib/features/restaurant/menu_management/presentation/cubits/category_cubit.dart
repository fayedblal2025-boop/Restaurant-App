import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/usecases/category_usecases.dart';
import 'category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  final GetCategoriesUseCase getCategoriesUseCase;
  final AddCategoryUseCase addCategoryUseCase;
  final UpdateCategoryUseCase updateCategoryUseCase;
  final DeleteCategoryUseCase deleteCategoryUseCase;

  List<CategoryEntity> _cachedCategories = [];

  CategoryCubit({
    required this.getCategoriesUseCase,
    required this.addCategoryUseCase,
    required this.updateCategoryUseCase,
    required this.deleteCategoryUseCase,
  }) : super(const CategoryInitial());

  Future<void> loadCategories({String? restaurantId}) async {
    emit(const CategoryLoading());
    final result = await getCategoriesUseCase(GetCategoriesParams(restaurantId: restaurantId));
    result.fold(
      (failure) => emit(CategoryError(failure.message)),
      (categories) {
        _cachedCategories = categories;
        emit(CategoryLoaded(
          categories: categories,
          selectedCategoryId: categories.isNotEmpty ? categories.first.id : null,
        ));
      },
    );
  }

  void selectCategory(String? categoryId) {
    if (state is CategoryLoaded) {
      final current = state as CategoryLoaded;
      emit(current.copyWith(selectedCategoryId: categoryId));
    }
  }

  Future<void> addCategory(CategoryEntity category, {File? imageFile}) async {
    final result = await addCategoryUseCase(
      SaveCategoryParams(category: category, imageFile: imageFile),
    );
    result.fold(
      (failure) => emit(CategoryError(failure.message)),
      (newCategory) {
        _cachedCategories = [..._cachedCategories, newCategory];
        emit(CategoryLoaded(
          categories: _cachedCategories,
          selectedCategoryId: newCategory.id,
        ));
      },
    );
  }

  Future<void> updateCategory(CategoryEntity category, {File? imageFile}) async {
    final result = await updateCategoryUseCase(
      SaveCategoryParams(category: category, imageFile: imageFile),
    );
    result.fold(
      (failure) => emit(CategoryError(failure.message)),
      (updated) {
        _cachedCategories = _cachedCategories
            .map((c) => c.id == updated.id ? updated : c)
            .toList();
        emit(CategoryLoaded(
          categories: _cachedCategories,
          selectedCategoryId: updated.id,
        ));
      },
    );
  }

  Future<void> deleteCategory(String id) async {
    final result = await deleteCategoryUseCase(id);
    result.fold(
      (failure) => emit(CategoryError(failure.message)),
      (_) {
        _cachedCategories = _cachedCategories.where((c) => c.id != id).toList();
        emit(CategoryLoaded(
          categories: _cachedCategories,
          selectedCategoryId: _cachedCategories.isNotEmpty ? _cachedCategories.first.id : null,
        ));
      },
    );
  }
}
