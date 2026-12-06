import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:restaurant_app/core/error/exceptions.dart';
import '../models/category_model.dart';

abstract class CategoryRemoteDataSource {
  Future<List<CategoryModel>> getCategories({String? restaurantId});
  Future<CategoryModel> addCategory(CategoryModel category, {File? imageFile});
  Future<CategoryModel> updateCategory(CategoryModel category, {File? imageFile});
  Future<void> deleteCategory(String categoryId);
  Future<String> uploadCategoryImage(File file, String path);
}

class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final SupabaseClient _client;

  CategoryRemoteDataSourceImpl({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  @override
  Future<List<CategoryModel>> getCategories({String? restaurantId}) async {
    try {
      var query = _client.from('categories').select();
      if (restaurantId != null) {
        query = query.eq('restaurant_id', restaurantId);
      }
      final response = await query.order('sort_order', ascending: true);
      return (response as List<dynamic>)
          .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<String> uploadCategoryImage(File file, String path) async {
    try {
      String cleanPath = path;
      if (cleanPath.startsWith('menu-images/')) {
        cleanPath = cleanPath.substring('menu-images/'.length);
      }
      if (cleanPath.startsWith('/')) {
        cleanPath = cleanPath.substring(1);
      }

      await _client.storage
          .from('menu-images')
          .upload(cleanPath, file, fileOptions: const FileOptions(upsert: true));

      final publicUrl = _client.storage
          .from('menu-images')
          .getPublicUrl(cleanPath)
          .replaceAll('menu-images/menu-images/', 'menu-images/');
      return publicUrl;
    } catch (e) {
      throw ServerException(message: 'Failed to upload category image: $e');
    }
  }

  @override
  Future<CategoryModel> addCategory(CategoryModel category, {File? imageFile}) async {
    try {
      String? imageUrl = category.imageUrl;
      if (imageFile != null) {
        final path =
            'categories/${DateTime.now().millisecondsSinceEpoch}_${const Uuid().v4().substring(0, 8)}.jpg';
        try {
          imageUrl = await uploadCategoryImage(imageFile, path);
        } catch (e) {
          debugPrint('Category image upload fallback: $e');
        }
      }

      final finalCat = category.copyWith(imageUrl: imageUrl);
      final response = await _client
          .from('categories')
          .insert(finalCat.toJson())
          .select()
          .single();
      return CategoryModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<CategoryModel> updateCategory(CategoryModel category, {File? imageFile}) async {
    try {
      String? imageUrl = category.imageUrl;
      if (imageFile != null) {
        final path =
            'categories/${DateTime.now().millisecondsSinceEpoch}_${const Uuid().v4().substring(0, 8)}.jpg';
        try {
          imageUrl = await uploadCategoryImage(imageFile, path);
        } catch (e) {
          debugPrint('Category image upload fallback: $e');
        }
      }

      final finalCat = category.copyWith(imageUrl: imageUrl);
      final response = await _client
          .from('categories')
          .update(finalCat.toJson())
          .eq('id', category.id)
          .select()
          .single();
      return CategoryModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _client.from('categories').delete().eq('id', categoryId);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
