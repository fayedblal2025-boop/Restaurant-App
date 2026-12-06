import 'package:dartz/dartz.dart';
import 'package:restaurant_app/core/error/failures.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';
import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<Either<Failure, List<OrderEntity>>> getOrders({
    String? customerId,
    OrderStatus? status,
  });
  Future<Either<Failure, OrderEntity>> getOrderById(String orderId);
  Future<Either<Failure, OrderEntity>> createOrder(OrderEntity order);
  Future<Either<Failure, OrderEntity>> updateOrderStatus(String orderId, OrderStatus status);
  Stream<List<OrderEntity>> streamOrders({
    String? customerId,
    OrderStatus? status,
  });
}
