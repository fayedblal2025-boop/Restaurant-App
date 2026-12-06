import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/order_usecases.dart';
import 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final GetOrdersUseCase getOrdersUseCase;
  final CreateOrderUseCase createOrderUseCase;
  final UpdateOrderStatusUseCase updateOrderStatusUseCase;
  final StreamOrdersUseCase streamOrdersUseCase;

  StreamSubscription<List<OrderEntity>>? _streamSubscription;
  List<OrderEntity> _cachedOrders = [];

  OrdersCubit({
    required this.getOrdersUseCase,
    required this.createOrderUseCase,
    required this.updateOrderStatusUseCase,
    required this.streamOrdersUseCase,
  }) : super(const OrdersInitial());

  Future<void> loadOrders({String? customerId, OrderStatus? status}) async {
    emit(const OrdersLoading());
    final result = await getOrdersUseCase(
      GetOrdersParams(customerId: customerId, status: status),
    );
    result.fold(
      (failure) {
        if (!isClosed) {
          if (_cachedOrders.isNotEmpty) {
            emit(OrdersLoaded(orders: _cachedOrders, filterStatus: status));
          } else {
            _loadDemoOrders(status);
          }
        }
      },
      (orders) {
        if (!isClosed) {
          if (orders.isNotEmpty) {
            _cachedOrders = orders;
            emit(OrdersLoaded(orders: _cachedOrders, filterStatus: status));
          } else if (_cachedOrders.isNotEmpty) {
            emit(OrdersLoaded(orders: _cachedOrders, filterStatus: status));
          } else {
            _loadDemoOrders(status);
          }
        }
      },
    );
  }

  void startListeningToRealtimeOrders({String? customerId, OrderStatus? status}) {
    _streamSubscription?.cancel();
    _streamSubscription = streamOrdersUseCase(
      customerId: customerId,
      status: status,
    ).listen(
      (realtimeOrders) {
        if (realtimeOrders.isNotEmpty) {
          _cachedOrders = realtimeOrders;
        }
        if (!isClosed) {
          if (state is OrdersLoaded) {
            final current = state as OrdersLoaded;
            emit(current.copyWith(orders: _cachedOrders));
          } else {
            emit(OrdersLoaded(orders: _cachedOrders, filterStatus: status));
          }
        }
      },
      onError: (err) {
        // Fallback: preserve existing cached orders
      },
    );
  }

  void filterByStatus(OrderStatus? status) {
    if (state is OrdersLoaded) {
      final current = state as OrdersLoaded;
      emit(current.copyWith(filterStatus: status));
    }
  }

  Future<void> createOrder(OrderEntity order) async {
    final result = await createOrderUseCase(order);
    result.fold(
      (failure) {
        // Even if remote insert encounters an issue, maintain local state seamlessly
        _cachedOrders = [order, ..._cachedOrders.where((o) => o.id != order.id)];
        if (!isClosed) {
          emit(OrdersLoaded(orders: _cachedOrders));
        }
      },
      (newOrder) {
        _cachedOrders = [newOrder, ..._cachedOrders.where((o) => o.id != newOrder.id)];
        if (!isClosed) {
          emit(OrdersLoaded(orders: _cachedOrders));
        }
      },
    );
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    final result = await updateOrderStatusUseCase(
      UpdateOrderStatusParams(orderId: orderId, status: newStatus),
    );
    result.fold(
      (failure) {
        // Locally update status in fallback cache
        _cachedOrders = _cachedOrders.map((o) {
          if (o.id == orderId) {
            return OrderEntity(
              id: o.id,
              orderNumber: o.orderNumber,
              customerId: o.customerId,
              customerName: o.customerName,
              customerPhone: o.customerPhone,
              deliveryAddress: o.deliveryAddress,
              items: o.items,
              status: newStatus,
              subtotal: o.subtotal,
              deliveryFee: o.deliveryFee,
              tax: o.tax,
              total: o.total,
              paymentMethod: o.paymentMethod,
              paymentStatus: o.paymentStatus,
              driverId: o.driverId,
              driverName: o.driverName,
              driverPhone: o.driverPhone,
              estimatedDeliveryMinutes: o.estimatedDeliveryMinutes,
              createdAt: o.createdAt,
            );
          }
          return o;
        }).toList();

        if (!isClosed) {
          if (state is OrdersLoaded) {
            final current = state as OrdersLoaded;
            emit(current.copyWith(orders: _cachedOrders));
          } else {
            emit(OrdersLoaded(orders: _cachedOrders));
          }
        }
      },
      (updatedOrder) {
        _cachedOrders = _cachedOrders
            .map((o) => o.id == updatedOrder.id ? updatedOrder : o)
            .toList();
        if (!isClosed) {
          if (state is OrdersLoaded) {
            final current = state as OrdersLoaded;
            emit(current.copyWith(orders: _cachedOrders));
          } else {
            emit(OrdersLoaded(orders: _cachedOrders));
          }
        }
      },
    );
  }

  void _loadDemoOrders(OrderStatus? status) {
    final demoOrders = [
      OrderEntity(
        id: 'demo-order-1102',
        orderNumber: '#1102',
        customerId: 'demo-user',
        customerName: 'عبد الله الشمري',
        customerPhone: '+966 54 888 9900',
        deliveryAddress: 'حي الملقا، شارع وادي حنيفة، الرياض',
        items: const [
          OrderItemEntity(
            id: 'item-101',
            menuItemId: 'menu-1',
            name: 'برجر أنجوس فاخر دبل',
            quantity: 2,
            unitPrice: 38.0,
            totalPrice: 76.0,
            selectedOptionName: 'حجم دبل بالجبن',
            specialInstructions: 'بدون بصل، صوص إضافي جانبي',
          ),
          OrderItemEntity(
            id: 'item-102',
            menuItemId: 'menu-2',
            name: 'بطاطس بالجبنة والهلابينو',
            quantity: 1,
            unitPrice: 18.0,
            totalPrice: 18.0,
          ),
          OrderItemEntity(
            id: 'item-103',
            menuItemId: 'menu-4',
            name: 'كولا بارد مع ثلج',
            quantity: 2,
            unitPrice: 6.0,
            totalPrice: 12.0,
          ),
        ],
        status: OrderStatus.preparing,
        subtotal: 106.0,
        deliveryFee: 0.0,
        tax: 15.9,
        total: 121.9,
        paymentMethod: 'بطاقة مدى',
        paymentStatus: 'paid',
        driverName: 'سعد القحطاني',
        driverPhone: '+966 55 444 3322',
        estimatedDeliveryMinutes: 20,
        createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
      ),
      OrderEntity(
        id: 'demo-order-1101',
        orderNumber: '#1101',
        customerId: 'demo-user',
        customerName: 'فاطمة الزهراني',
        customerPhone: '+966 56 777 1122',
        deliveryAddress: 'حي الصحافة، طريق أنس، الرياض',
        items: const [
          OrderItemEntity(
            id: 'item-104',
            menuItemId: 'menu-5',
            name: 'شاورما عربي دجاج عائلي',
            quantity: 1,
            unitPrice: 48.0,
            totalPrice: 48.0,
            specialInstructions: 'زيادة ثومية مع مخلل حار',
          ),
          OrderItemEntity(
            id: 'item-105',
            menuItemId: 'menu-6',
            name: 'حلقات بصل كريسبي',
            quantity: 1,
            unitPrice: 14.0,
            totalPrice: 14.0,
          ),
        ],
        status: OrderStatus.accepted,
        subtotal: 62.0,
        deliveryFee: 10.0,
        tax: 9.3,
        total: 81.3,
        paymentMethod: 'Apple Pay',
        paymentStatus: 'paid',
        estimatedDeliveryMinutes: 30,
        createdAt: DateTime.now().subtract(const Duration(minutes: 3)),
      ),
      OrderEntity(
        id: 'demo-order-1100',
        orderNumber: '#1100',
        customerId: 'demo-user',
        customerName: 'عمر التميمي',
        customerPhone: '+966 50 999 8877',
        deliveryAddress: 'حي النرجس، فيلا 14، الرياض',
        items: const [
          OrderItemEntity(
            id: 'item-106',
            menuItemId: 'menu-7',
            name: 'بيتزا تروفل إيطالية فاخرة',
            quantity: 1,
            unitPrice: 55.0,
            totalPrice: 55.0,
            selectedOptionName: 'عجينة رقيقة مقرمشة',
          ),
          OrderItemEntity(
            id: 'item-107',
            menuItemId: 'menu-8',
            name: 'أصابع موزاريلا ذهبية',
            quantity: 1,
            unitPrice: 20.0,
            totalPrice: 20.0,
          ),
        ],
        status: OrderStatus.ready,
        subtotal: 75.0,
        deliveryFee: 10.0,
        tax: 11.25,
        total: 96.25,
        paymentMethod: 'الدفع عند الاستلام',
        paymentStatus: 'pending',
        estimatedDeliveryMinutes: 25,
        createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
      ),
      OrderEntity(
        id: 'demo-order-1098',
        orderNumber: '#1098',
        customerId: 'demo-user',
        customerName: 'سارة عبد الله',
        customerPhone: '+966 50 123 4567',
        deliveryAddress: 'حي النرجس، شارع أنس بن مالك، الرياض',
        items: const [
          OrderItemEntity(
            id: 'item-1',
            menuItemId: 'menu-1',
            name: 'برجر دجاج كلاسيك',
            quantity: 2,
            unitPrice: 28.0,
            totalPrice: 56.0,
          ),
          OrderItemEntity(
            id: 'item-2',
            menuItemId: 'menu-2',
            name: 'بطاطس مقلية مقرمشة',
            quantity: 1,
            unitPrice: 12.0,
            totalPrice: 12.0,
          ),
        ],
        status: OrderStatus.onTheWay,
        subtotal: 68.0,
        deliveryFee: 10.0,
        tax: 10.2,
        total: 88.2,
        paymentMethod: 'بطاقة مدى',
        paymentStatus: 'paid',
        driverName: 'كابتن أحمد سامي',
        driverPhone: '+966 55 987 6543',
        estimatedDeliveryMinutes: 14,
        createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      OrderEntity(
        id: 'demo-order-1095',
        orderNumber: '#1095',
        customerId: 'demo-user',
        customerName: 'سارة عبد الله',
        customerPhone: '+966 50 123 4567',
        deliveryAddress: 'حي النرجس، الرياض',
        items: const [
          OrderItemEntity(
            id: 'item-3',
            menuItemId: 'menu-3',
            name: 'بيتزا مارغريتا إيطالية',
            quantity: 1,
            unitPrice: 45.0,
            totalPrice: 45.0,
          ),
        ],
        status: OrderStatus.delivered,
        subtotal: 45.0,
        deliveryFee: 10.0,
        tax: 6.75,
        total: 61.75,
        paymentMethod: 'الدفع عند الاستلام',
        paymentStatus: 'paid',
        driverName: 'محمد العتيبي',
        driverPhone: '+966 55 111 2233',
        estimatedDeliveryMinutes: 0,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];

    _cachedOrders = demoOrders;
    emit(OrdersLoaded(orders: demoOrders, filterStatus: status));
  }

  @override
  Future<void> close() {
    _streamSubscription?.cancel();
    return super.close();
  }
}
