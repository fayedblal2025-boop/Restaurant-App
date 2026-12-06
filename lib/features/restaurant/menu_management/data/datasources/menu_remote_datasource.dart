import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:restaurant_app/core/error/exceptions.dart';
import '../models/menu_item_model.dart';

abstract class MenuRemoteDataSource {
  Future<List<MenuItemModel>> getMenuItems({
    String? restaurantId,
    String? categoryId,
    String? searchQuery,
  });
  Future<MenuItemModel> getMenuItemById(String id);
  Future<MenuItemModel> addMenuItem(MenuItemModel item, {File? imageFile});
  Future<MenuItemModel> updateMenuItem(MenuItemModel item, {File? imageFile});
  Future<void> deleteMenuItem(String id);
  Future<MenuItemModel> toggleAvailability(String id, bool isAvailable);
  Future<String> uploadImage(File file, String path);
}

class MenuRemoteDataSourceImpl implements MenuRemoteDataSource {
  final SupabaseClient _client;

  MenuRemoteDataSourceImpl({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  @override
  Future<List<MenuItemModel>> getMenuItems({
    String? restaurantId,
    String? categoryId,
    String? searchQuery,
  }) async {
    try {
      var query = _client.from('menu_items').select();

      if (restaurantId != null) {
        query = query.eq('restaurant_id', restaurantId);
      }
      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.eq('category_id', categoryId);
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        query = query.ilike('name', '%$searchQuery%');
      }

      final response = await query.order('created_at', ascending: false);
      return (response as List<dynamic>)
          .map((json) => MenuItemModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<MenuItemModel> getMenuItemById(String id) async {
    try {
      final response =
          await _client.from('menu_items').select().eq('id', id).single();
      return MenuItemModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<String> uploadImage(File file, String path) async {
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
      throw ServerException(message: 'Failed to upload image: $e');
    }
  }

  @override
  Future<MenuItemModel> addMenuItem(MenuItemModel item, {File? imageFile}) async {
    try {
      String? imageUrl = item.imageUrl;
      if (imageFile != null) {
        final path = 'items/${DateTime.now().millisecondsSinceEpoch}_${const Uuid().v4().substring(0, 8)}.jpg';
        try {
          imageUrl = await uploadImage(imageFile, path);
        } catch (uploadErr) {
          // Fallback: don't block meal creation if storage bucket is not configured yet
        }
      }

      final finalItem = item.copyWith(imageUrl: imageUrl);
      dynamic response;
      try {
        response = await _client
            .from('menu_items')
            .insert(finalItem.toJson())
            .select()
            .single();
      } catch (e) {
        final errStr = e.toString();
        if (errStr.contains('PGRST204') ||
            errStr.contains('addons') ||
            errStr.contains('options')) {
          // Fallback if addons/options JSONB columns are not created on remote DB yet
          response = await _client
              .from('menu_items')
              .insert(finalItem.toDbJson(includeRelations: false))
              .select()
              .single();
        } else {
          rethrow;
        }
      }

      // Try inserting into item_addons if present and relational table exists
      if (finalItem.addons.isNotEmpty) {
        try {
          final addonsPayload = finalItem.addons.map((a) => {
            'menu_item_id': response['id'],
            'name': a.name,
            'price': a.price,
            'max_quantity': a.maxQuantity,
          }).toList();
          await _client.from('item_addons').insert(addonsPayload);
        } catch (_) {}
      }

      return MenuItemModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<MenuItemModel> updateMenuItem(MenuItemModel item, {File? imageFile}) async {
    try {
      String? imageUrl = item.imageUrl;
      if (imageFile != null) {
        final path = 'items/${DateTime.now().millisecondsSinceEpoch}_${const Uuid().v4().substring(0, 8)}.jpg';
        try {
          imageUrl = await uploadImage(imageFile, path);
        } catch (uploadErr) {
          // Keep current imageUrl if upload fails
        }
      }

      final finalItem = item.copyWith(imageUrl: imageUrl);
      dynamic response;
      try {
        response = await _client
            .from('menu_items')
            .update(finalItem.toJson())
            .eq('id', item.id)
            .select()
            .single();
      } catch (e) {
        final errStr = e.toString();
        if (errStr.contains('PGRST204') ||
            errStr.contains('addons') ||
            errStr.contains('options')) {
          response = await _client
              .from('menu_items')
              .update(finalItem.toDbJson(includeRelations: false))
              .eq('id', item.id)
              .select()
              .single();
        } else {
          rethrow;
        }
      }

      return MenuItemModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteMenuItem(String id) async {
    try {
      await _client.from('menu_items').delete().eq('id', id);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<MenuItemModel> toggleAvailability(String id, bool isAvailable) async {
    try {
      final response = await _client
          .from('menu_items')
          .update({'is_available': isAvailable})
          .eq('id', id)
          .select()
          .single();

      return MenuItemModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
