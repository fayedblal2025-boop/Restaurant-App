import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';
import 'package:restaurant_app/shared/enums/user_role.dart';
import 'package:restaurant_app/features/customer/cart/presentation/cubits/cart_cubit.dart';
import 'package:restaurant_app/features/customer/cart/domain/entities/cart_item_entity.dart';
import 'package:restaurant_app/features/restaurant/menu_management/domain/entities/menu_item_entity.dart';
import 'package:restaurant_app/features/customer/payment/presentation/cubits/wallet_cubit.dart';
import 'package:restaurant_app/features/customer/payment/presentation/cubits/wallet_state.dart';
import 'package:restaurant_app/features/customer/payment/domain/entities/payment_entity.dart';
import 'package:restaurant_app/features/customer/payment/domain/entities/wallet_entity.dart';
import 'package:restaurant_app/features/customer/loyalty/presentation/cubits/loyalty_cubit.dart';
import 'package:restaurant_app/features/customer/loyalty/domain/entities/loyalty_entity.dart';
import 'package:restaurant_app/features/customer/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:restaurant_app/features/customer/notifications/domain/entities/notification_entity.dart';
import 'package:restaurant_app/features/restaurant/promotions/presentation/cubits/promotions_cubit.dart';
import 'package:restaurant_app/features/customer/reviews/presentation/cubits/reviews_cubit.dart';
import 'package:restaurant_app/features/customer/reviews/domain/entities/review_entity.dart';
import 'package:restaurant_app/features/restaurant/reports/presentation/cubits/reports_cubit.dart';
import 'package:restaurant_app/features/customer/orders/data/models/order_model.dart';
import 'package:restaurant_app/features/customer/orders/domain/entities/order_entity.dart';
import 'package:restaurant_app/features/admin/presentation/cubits/admin_cubit.dart';
import 'package:restaurant_app/features/admin/presentation/cubits/admin_state.dart';

/// Helper: SupabaseClient مخصص للاختبارات بدون مصادقة
/// يتيح للمُنشئات العمل بدون Supabase.instance.client
SupabaseClient _testClient() {
  return SupabaseClient(
    'https://bosdxuyfplshrymgjfkm.supabase.co',
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJvc2R4dXlmcGxzaHJ5bWdqZmttIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODk3NTQ5NDcsImV4cCI6MjEwNTMzMDk0N30.RFGprF5CRFdl6YKWjE2c93xYkqKPv2t8hF9SMs7fB9Y',
  );
}

void main() {
  group('UserRole & OrderStatus Tests', () {
    test('UserRole permissions and arabic names', () {
      expect(UserRole.superAdmin.canAccessDashboard, true);
      expect(UserRole.restaurantManager.canAccessDashboard, true);
      expect(UserRole.kitchenStaff.canAccessDashboard, true);
      expect(UserRole.customer.canAccessDashboard, false);
      expect(UserRole.driver.canAccessDashboard, false);

      expect(UserRole.superAdmin.arabicName, contains('مدير النظام'));
      expect(UserRole.driver.arabicName, contains('مندوب'));
    });

    test('OrderStatus arabic names and next status transitions', () {
      expect(OrderStatus.pending.arabicName, 'قيد الانتظار');
      expect(OrderStatus.preparing.arabicName, 'جاري التحضير');
      expect(OrderStatus.ready.arabicName, 'جاهز للاستلام');
      expect(OrderStatus.onTheWay.arabicName, 'في الطريق');
      expect(OrderStatus.delivered.arabicName, 'تم التسليم');

      expect(OrderStatus.pending.nextStatus, OrderStatus.accepted);
      expect(OrderStatus.accepted.nextStatus, OrderStatus.preparing);
      expect(OrderStatus.preparing.nextStatus, OrderStatus.ready);
      expect(OrderStatus.ready.nextStatus, OrderStatus.pickedUp);
      expect(OrderStatus.pickedUp.nextStatus, OrderStatus.onTheWay);
      expect(OrderStatus.onTheWay.nextStatus, OrderStatus.delivered);
    });
  });

  group('CartCubit Tests', () {
    late CartCubit cartCubit;

    setUp(() {
      cartCubit = CartCubit();
    });

    tearDown(() {
      cartCubit.close();
    });

    final testMenuItem = MenuItemEntity(
      id: 'item-1',
      categoryId: 'cat-1',
      name: 'برجر الفخامة دبل',
      description: 'برجر لحم أنجوس مشوي',
      price: 45.0,
      isAvailable: true,
      createdAt: DateTime.now(),
    );

    test('Initial cart is empty', () {
      expect(cartCubit.state.items.isEmpty, true);
      expect(cartCubit.state.subtotal, 0.0);
      expect(cartCubit.state.total, 0.0);
    });

    test('Adding item updates subtotal and total accurately', () {
      final cartItem = CartItemEntity(
        id: 'cart-item-1',
        menuItem: testMenuItem,
        quantity: 2,
      );

      cartCubit.addItem(cartItem);

      expect(cartCubit.state.items.length, 1);
      expect(cartCubit.state.subtotal, 90.0);
      expect(cartCubit.state.calculatedDeliveryFee, 10.0);
      expect(cartCubit.state.calculatedTax, 13.5);
      expect(cartCubit.state.total, 113.5);
    });

    test('Free delivery applies when subtotal exceeds 100 SAR', () {
      final cartItem = CartItemEntity(
        id: 'cart-item-2',
        menuItem: testMenuItem,
        quantity: 3, // 3 * 45 = 135 SAR (> 100)
      );

      cartCubit.addItem(cartItem);

      expect(cartCubit.state.subtotal, 135.0);
      expect(cartCubit.state.calculatedDeliveryFee, 0.0); // FREE DELIVERY!
    });

    test('Applying valid promo code applies 10% discount', () {
      final cartItem = CartItemEntity(
        id: 'cart-item-3',
        menuItem: testMenuItem,
        quantity: 2, // 90 SAR
      );

      cartCubit.addItem(cartItem);
      cartCubit.applyPromoCode('WELCOME10');

      expect(cartCubit.state.promoCode, 'WELCOME10');
      expect(cartCubit.state.discountAmount, 9.0); // 10% of 90 SAR
    });

    test('Clearing cart resets all calculations', () {
      final cartItem = CartItemEntity(
        id: 'cart-item-4',
        menuItem: testMenuItem,
        quantity: 1,
      );

      cartCubit.addItem(cartItem);
      cartCubit.clearCart();

      expect(cartCubit.state.items.isEmpty, true);
      expect(cartCubit.state.total, 0.0);
    });
  });

  group('WalletCubit Tests', () {
    late WalletCubit walletCubit;

    setUp(() {
      // تمرير client اختباري لتجنب الحاجة إلى Supabase.instance
      walletCubit = WalletCubit(client: _testClient());
    });

    tearDown(() {
      walletCubit.close();
    });

    test('Initial wallet has positive demo balance and transactions', () {
      expect(walletCubit.state is WalletLoaded, true);
      final state = walletCubit.state as WalletLoaded;
      expect(state.wallet.balance, greaterThan(0));
      expect(state.wallet.transactions.isNotEmpty, true);
    });

    test('Top-up increases balance and adds deposit transaction', () {
      final initialBalance = (walletCubit.state as WalletLoaded).wallet.balance;
      walletCubit.topUpBalance(100.0, PaymentMethodType.creditCard);

      final updatedState = walletCubit.state as WalletLoaded;
      expect(updatedState.wallet.balance, initialBalance + 100.0);
      expect(updatedState.wallet.transactions.first.type, WalletTransactionType.deposit);
    });

    test('deductForOrder deducts balance when affordable and fails when balance is insufficient', () {
      final canAfford = walletCubit.canAfford(50.0);
      expect(canAfford, true);

      final success = walletCubit.deductForOrder(50.0, '1001');
      expect(success, true);

      final failed = walletCubit.deductForOrder(999999.0, '1002');
      expect(failed, false);
    });
  });

  group('LoyaltyCubit Tests', () {
    late LoyaltyCubit loyaltyCubit;

    setUp(() {
      loyaltyCubit = LoyaltyCubit(client: _testClient());
    });

    tearDown(() {
      loyaltyCubit.close();
    });

    test('Initial loyalty is loaded with available rewards', () {
      expect(loyaltyCubit.state is LoyaltyLoaded, true);
      final state = loyaltyCubit.state as LoyaltyLoaded;
      expect(state.loyalty.totalPoints, greaterThan(0));
      expect(state.loyalty.availableRewards.isNotEmpty, true);
    });

    test('Adding points upgrades tier when crossing threshold', () {
      // Adding 1000 points pushes total points >= 1500 (Platinum tier)
      loyaltyCubit.addPoints(1000);
      final state = loyaltyCubit.state as LoyaltyLoaded;
      expect(state.loyalty.tier, LoyaltyTier.platinum);
    });

    test('Redeeming reward deducts points', () async {
      final initialState = loyaltyCubit.state as LoyaltyLoaded;
      final reward = initialState.loyalty.availableRewards.first;
      final initialPoints = initialState.loyalty.totalPoints;

      final success = await loyaltyCubit.redeemReward(reward.id);
      expect(success, true);

      final updatedState = loyaltyCubit.state as LoyaltyLoaded;
      expect(updatedState.loyalty.totalPoints, initialPoints - reward.pointsRequired);
    });
  });

  group('NotificationsCubit Tests', () {
    late NotificationsCubit notifCubit;

    setUp(() {
      notifCubit = NotificationsCubit(client: _testClient());
    });

    tearDown(() {
      notifCubit.close();
    });

    test('Adding notification prepends to list and increases unread count', () {
      final initialCount = (notifCubit.state as NotificationsLoaded).unreadCount;
      notifCubit.addNotification(
        title: 'وجبتك في الطريق',
        body: 'المندوب وصل إلى موقعك الآن',
        type: NotificationType.orderStatus,
      );

      final state = notifCubit.state as NotificationsLoaded;
      expect(state.unreadCount, initialCount + 1);
      expect(state.notifications.first.title, 'وجبتك في الطريق');
    });

    test('Marking all as read resets unreadCount to zero', () {
      notifCubit.markAllAsRead();
      final state = notifCubit.state as NotificationsLoaded;
      expect(state.unreadCount, 0);
    });
  });

  group('PromotionsCubit Tests', () {
    late PromotionsCubit promoCubit;

    setUp(() async {
      promoCubit = PromotionsCubit(client: _testClient());
      // انتظار التحميل غير المتزامن (Supabase fallback → Demo)
      await Future.delayed(const Duration(seconds: 2));
    });

    tearDown(() {
      promoCubit.close();
    });

    test('Loads active promotions and toggles active status', () {
      expect(promoCubit.state is PromotionsLoaded, true);
      final state = promoCubit.state as PromotionsLoaded;
      expect(state.promotions.isNotEmpty, true);

      final promoId = state.promotions.first.id;
      final initialActive = state.promotions.first.isActive;

      promoCubit.togglePromotionStatus(promoId);
      final updatedState = promoCubit.state as PromotionsLoaded;
      expect(updatedState.promotions.firstWhere((p) => p.id == promoId).isActive, !initialActive);
    });
  });

  group('ReviewsCubit Tests', () {
    late ReviewsCubit reviewsCubit;

    setUp(() async {
      reviewsCubit = ReviewsCubit(client: _testClient());
      // انتظار التحميل غير المتزامن (Supabase fallback → Demo)
      await Future.delayed(const Duration(seconds: 2));
    });

    tearDown(() {
      reviewsCubit.close();
    });

    test('Calculates average rating correctly and adding review updates state', () {
      expect(reviewsCubit.state is ReviewsLoaded, true);
      final initialState = reviewsCubit.state as ReviewsLoaded;
      expect(initialState.averageRating, greaterThan(4.0));

      final initialCount = initialState.reviews.length;
      reviewsCubit.addReview(
        ReviewEntity(
          id: 'test-review-id',
          orderId: '1099',
          customerName: 'فيصل السعيد',
          foodRating: 5.0,
          deliveryRating: 5.0,
          comment: 'أفضل تجربة شاورما في الرياض! التوصيل كان خلال 15 دقيقة فقط.',
          createdAt: DateTime.now(),
        ),
      );

      final updatedState = reviewsCubit.state as ReviewsLoaded;
      expect(updatedState.reviews.length, initialCount + 1);
    });
  });

  group('ReportsCubit Tests', () {
    late ReportsCubit reportsCubit;

    setUp(() {
      reportsCubit = ReportsCubit(client: _testClient());
    });

    tearDown(() {
      reportsCubit.close();
    });

    test('Loads sales report and updates upon period change', () async {
      // انتظر تحميل التقارير من Supabase أو fallback إلى Demo
      await Future.delayed(const Duration(seconds: 2));

      final state = reportsCubit.state;
      expect(state is ReportsLoaded, true);

      final loaded = state as ReportsLoaded;
      expect(loaded.data.todaySales, greaterThanOrEqualTo(0));
      expect(loaded.data.topSellingItems.isNotEmpty, true);

      reportsCubit.setPeriod('week');
      final updatedState = reportsCubit.state as ReportsLoaded;
      expect(updatedState.selectedPeriod, 'week');
    });
  });

  group('AppButton Tests', () {
    testWidgets('AppButton renders safely without overflow in constrained width', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 200,
                child: AppButton(
                  text: 'تتبع الطلب ومسار الكابتن مباشرة 🛵🗺️',
                  icon: Icons.navigation_rounded,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(AppButton), findsOneWidget);
    });
  });

  group('OrderModel & Supabase Schema Tests', () {
    test('toSupabaseJson strips items column and validates UUIDs to prevent PGRST204', () {
      final order = OrderModel(
        id: 'c8f7d9e2-4b1a-4c2d-8e3f-1a2b3c4d5e6f',
        orderNumber: '#1001',
        customerId: 'invalid-non-uuid-string',
        customerName: 'سارة عبد الله',
        deliveryAddress: 'الرياض',
        items: const [
          OrderItemEntity(
            id: 'item-1',
            menuItemId: 'menu-1',
            name: 'شاورما دجاج',
            quantity: 2,
            unitPrice: 20.0,
            totalPrice: 40.0,
          ),
        ],
        status: OrderStatus.pending,
        subtotal: 40.0,
        deliveryFee: 10.0,
        tax: 6.0,
        total: 56.0,
        createdAt: DateTime.now(),
      );

      final json = order.toSupabaseJson();

      // Crucial: Must NOT contain 'items' key which caused PGRST204
      expect(json.containsKey('items'), false);
      // Crucial: Invalid customerId must be converted to null
      expect(json['customer_id'], isNull);
      expect(json['order_number'], '#1001');
      expect(json['total'], 56.0);
    });

    test('OrderModel.fromJson correctly parses order_items from joined Supabase query', () {
      final json = {
        'id': 'c8f7d9e2-4b1a-4c2d-8e3f-1a2b3c4d5e6f',
        'order_number': '#1002',
        'customer_id': 'c8f7d9e2-4b1a-4c2d-8e3f-1a2b3c4d5e6f',
        'customer_name': 'خالد العتيبي',
        'delivery_address': 'حي الملقا',
        'status': 'preparing',
        'subtotal': 30.0,
        'delivery_fee': 10.0,
        'tax': 4.5,
        'total': 44.5,
        'order_items': [
          {
            'id': 'item-db-1',
            'menu_item_id': 'c8f7d9e2-4b1a-4c2d-8e3f-1a2b3c4d5e6f',
            'name': 'بيتزا بيبروني',
            'quantity': 1,
            'unit_price': 30.0,
            'total_price': 30.0,
            'selected_option': 'حجم كبير',
            'selected_addons': ['جبنة إضافية'],
          },
        ],
      };

      final parsed = OrderModel.fromJson(json);
      expect(parsed.orderNumber, '#1002');
      expect(parsed.items.length, 1);
      expect(parsed.items.first.name, 'بيتزا بيبروني');
      expect(parsed.items.first.selectedOptionName, 'حجم كبير');
      expect(parsed.items.first.selectedAddonsNames, ['جبنة إضافية']);
    });
  });

  group('AdminCubit Tests', () {
    late AdminCubit adminCubit;

    setUp(() {
      adminCubit = AdminCubit(supabase: _testClient());
    });

    tearDown(() {
      adminCubit.close();
    });

    test('loadAdminData loads users, settings, and live stats', () async {
      await adminCubit.loadAdminData();
      expect(adminCubit.state is AdminLoaded, true);
      final state = adminCubit.state as AdminLoaded;
      expect(state.users.isNotEmpty, true);
      expect(state.settings['restaurantName'], isNotNull);
      expect(state.stats['todaySales'], isNotNull);
      expect(state.stats['customerSatisfaction'], isNotNull);
    });

    test('updateSettings updates state and merges settings', () async {
      await adminCubit.loadAdminData();
      await adminCubit.updateSettings({'isOpen': false, 'deliveryFee': 20.0});
      final state = adminCubit.state as AdminLoaded;
      expect(state.settings['isOpen'], false);
      expect(state.settings['deliveryFee'], 20.0);
    });
  });
}
