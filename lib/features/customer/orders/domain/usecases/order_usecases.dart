import 'package:dartz/dartz.dart';
import 'package:restaurant_app/core/error/failures.dart';
import 'package:restaurant_app/core/usecases/usecase.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class GetOrdersParams {
  final String? customerId;
  final OrderStatus? status;

  const GetOrdersParams({this.customerId, this.status});
}

class GetOrdersUseCase implements UseCase<List<OrderEntity>, GetOrdersParams> {
  final OrderRepository repository;
  GetOrdersUseCase(this.repository);

  @override
  Future<Either<Failure, List<OrderEntity>>> call(GetOrdersParams params) {
    return repository.getOrders(
      customerId: params.customerId,
      status: params.status,
    );
  }
}

class CreateOrderUseCase implements UseCase<OrderEntity, OrderEntity> {
  final OrderRepository repository;
  CreateOrderUseCase(this.repository);

  @override
  Future<Either<Failure, OrderEntity>> call(OrderEntity params) {
    return repository.createOrder(params);
  }
}

class UpdateOrderStatusParams {
  final String orderId;
  final OrderStatus status;

  const UpdateOrderStatusParams({
    required this.orderId,
    required this.status,
  });
}

class UpdateOrderStatusUseCase
    implements UseCase<OrderEntity, UpdateOrderStatusParams> {
  final OrderRepository repository;
  UpdateOrderStatusUseCase(this.repository);

  @override
  Future<Either<Failure, OrderEntity>> call(UpdateOrderStatusParams params) {
    return repository.updateOrderStatus(params.orderId, params.status);
  }
}

class StreamOrdersUseCase {
  final OrderRepository repository;
  StreamOrdersUseCase(this.repository);

  Stream<List<OrderEntity>> call({String? customerId, OrderStatus? status}) {
    return repository.streamOrders(
      customerId: customerId,
      status: status,
    );
  }
}
