import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:restaurant_app/core/error/exceptions.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';
import '../models/order_model.dart';

abstract class OrderRemoteDataSource {
  Future<List<OrderModel>> getOrders({
    String? customerId,
    OrderStatus? status,
  });
  Future<OrderModel> getOrderById(String orderId);
  Future<OrderModel> createOrder(OrderModel order);
  Future<OrderModel> updateOrderStatus(String orderId, OrderStatus status);
  Stream<List<OrderModel>> streamOrders({
    String? customerId,
    OrderStatus? status,
  });
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final SupabaseClient _client;

  OrderRemoteDataSourceImpl({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  @override
  Future<List<OrderModel>> getOrders({
    String? customerId,
    OrderStatus? status,
  }) async {
    try {
      var query = _client.from('orders').select('*, order_items(*)');

      if (customerId != null) {
        query = query.eq('customer_id', customerId);
      }
      if (status != null) {
        query = query.eq('status', status.value);
      }

      final response = await query.order('created_at', ascending: false);
      return (response as List<dynamic>)
          .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Fallback: simple query if relational join on order_items is unavailable
      try {
        var fallbackQuery = _client.from('orders').select();

        if (customerId != null) {
          fallbackQuery = fallbackQuery.eq('customer_id', customerId);
        }
        if (status != null) {
          fallbackQuery = fallbackQuery.eq('status', status.value);
        }

        final response = await fallbackQuery.order('created_at', ascending: false);
        return (response as List<dynamic>)
            .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } catch (_) {
        throw ServerException(message: e.toString());
      }
    }
  }

  @override
  Future<OrderModel> getOrderById(String orderId) async {
    try {
      try {
        final response = await _client
            .from('orders')
            .select('*, order_items(*)')
            .eq('id', orderId)
            .single();
        return OrderModel.fromJson(response);
      } catch (_) {
        final response =
            await _client.from('orders').select().eq('id', orderId).single();
        return OrderModel.fromJson(response);
      }
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<OrderModel> createOrder(OrderModel order) async {
    try {
      // 1. Insert order record without 'items' key (which belongs in order_items)
      final orderData = order.toSupabaseJson();
      final response = await _client
          .from('orders')
          .insert(orderData)
          .select()
          .single();

      final createdOrderId = response['id'] as String;

      // 2. Insert items into order_items table
      if (order.items.isNotEmpty) {
        final itemsPayload = order.items.map((item) {
          final isMenuItemUuid = RegExp(
            r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
          ).hasMatch(item.menuItemId);

          return {
            'order_id': createdOrderId,
            'menu_item_id': isMenuItemUuid ? item.menuItemId : null,
            'name': item.name,
            'quantity': item.quantity,
            'unit_price': item.unitPrice,
            'total_price': item.totalPrice,
            'selected_option': item.selectedOptionName,
            'selected_addons': item.selectedAddonsNames,
            'special_instructions': item.specialInstructions,
          };
        }).toList();

        try {
          await _client.from('order_items').insert(itemsPayload);
        } catch (_) {
          // If order_items insert fails (e.g. policy constraint), main order is still created
        }
      }

      return order.copyWith(id: createdOrderId);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<OrderModel> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      final response = await _client
          .from('orders')
          .update({'status': status.value})
          .eq('id', orderId)
          .select()
          .single();
      return OrderModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Stream<List<OrderModel>> streamOrders({
    String? customerId,
    OrderStatus? status,
  }) {
    try {
      var stream = _client
          .from('orders')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false);

      return stream.map((rows) {
        var filtered = rows;
        if (customerId != null) {
          filtered = filtered.where((r) => r['customer_id'] == customerId).toList();
        }
        if (status != null) {
          filtered = filtered.where((r) => r['status'] == status.value).toList();
        }
        return filtered.map((json) => OrderModel.fromJson(json)).toList();
      });
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
