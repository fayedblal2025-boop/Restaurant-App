import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/di/injection.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/core/widgets/app_empty_state.dart';
import 'package:restaurant_app/features/customer/cart/presentation/cubits/cart_cubit.dart';
import 'package:restaurant_app/features/customer/cart/presentation/cubits/cart_state.dart';
import 'package:restaurant_app/features/customer/loyalty/presentation/cubits/loyalty_cubit.dart';
import 'package:restaurant_app/features/customer/notifications/domain/entities/notification_entity.dart';
import 'package:restaurant_app/features/customer/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:restaurant_app/features/customer/orders/domain/entities/order_entity.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_cubit.dart';
import 'package:restaurant_app/features/customer/payment/domain/entities/payment_entity.dart';
import 'package:restaurant_app/features/customer/payment/presentation/cubits/wallet_cubit.dart';
import 'package:restaurant_app/features/customer/payment/presentation/cubits/wallet_state.dart';
import 'package:restaurant_app/features/customer/payment/presentation/screens/wallet_screen.dart';
import 'package:restaurant_app/features/customer/tracking/presentation/screens/live_order_tracking_screen.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';
import 'package:uuid/uuid.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final code = _promoController.text.trim();
    if (code.isNotEmpty) {
      context.read<CartCubit>().applyPromoCode(code);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تطبيق الكوبون "$code" بنجاح 🎉'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'سلة المشتريات',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state.items.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'إفراغ السلة',
                icon: const Icon(Icons.delete_sweep_outlined, color: AppColors.error),
                onPressed: () {
                  context.read<CartCubit>().clearCart();
                },
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return AppEmptyState(
              title: 'سلة المشتريات فارغة',
              subtitle: 'استكشف قائمة الطعام الشهية واختر وجباتك المفضلة',
              icon: Icons.shopping_basket_outlined,
              actionText: 'تصفح القائمة',
              onAction: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    // Free delivery progress banner
                    if (state.subtotal < 100.0) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.local_shipping_outlined,
                                color: AppColors.primary, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'أضف بقيمة ${(100.0 - state.subtotal).toStringAsFixed(2)} ر.س إضافية للحصول على توصيل مجاني!',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Cart Items List
                    ...state.items.map((item) {
                      return FadeInUp(
                        duration: const Duration(milliseconds: 250),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark ? AppColors.borderDark : AppColors.borderLight,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Food image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  width: 65,
                                  height: 65,
                                  child: item.menuItem.imageUrl != null
                                      ? Image.network(
                                          item.menuItem.imageUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) =>
                                              Container(color: Colors.black12),
                                        )
                                      : Container(color: Colors.black12),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.menuItem.name,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? AppColors.textPrimaryDark
                                            : AppColors.textPrimaryLight,
                                      ),
                                    ),
                                    if (item.selectedOption != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'الحجم: ${item.selectedOption!.name}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? AppColors.textHintDark
                                              : AppColors.textHintLight,
                                        ),
                                      ),
                                    ],
                                    if (item.selectedAddons.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'إضافات: ${item.selectedAddons.map((a) => a.name).join("، ")}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? AppColors.textHintDark
                                              : AppColors.textHintLight,
                                        ),
                                      ),
                                    ],
                                    if (item.specialInstructions != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'ملاحظة: ${item.specialInstructions}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontStyle: FontStyle.italic,
                                          color: AppColors.secondary,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Text(
                                      '${item.totalPrice.toStringAsFixed(2)} ر.س',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Quantity Controls
                              Container(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.surfaceDark
                                      : AppColors.inputFillLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove, size: 16),
                                      onPressed: () {
                                        context.read<CartCubit>().updateQuantity(
                                              item.id,
                                              item.quantity - 1,
                                            );
                                      },
                                    ),
                                    Text(
                                      '${item.quantity}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add, size: 16),
                                      onPressed: () {
                                        context.read<CartCubit>().updateQuantity(
                                              item.id,
                                              item.quantity + 1,
                                            );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 12),

                    // ─── Promo Code Box ───
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_offer_outlined,
                              color: AppColors.secondary, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _promoController,
                              decoration: const InputDecoration(
                                hintText: 'أدخل كود الخصم (مثال: SAVE20)',
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _applyPromo,
                            child: const Text(
                              'تطبيق',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ─── Order Summary Breakdown ───
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تفاصيل الفاتورة',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _billRow('المجموع الفرعي',
                              '${state.subtotal.toStringAsFixed(2)} ر.س', isDark),
                          const SizedBox(height: 8),
                          _billRow(
                            'رسوم التوصيل',
                            state.calculatedDeliveryFee == 0.0
                                ? 'مجاناً 🎉'
                                : '${state.calculatedDeliveryFee.toStringAsFixed(2)} ر.س',
                            isDark,
                            color: state.calculatedDeliveryFee == 0.0
                                ? AppColors.success
                                : null,
                          ),
                          const SizedBox(height: 8),
                          _billRow('ضريبة القيمة المضافة (15%)',
                              '${state.calculatedTax.toStringAsFixed(2)} ر.س', isDark),
                          if (state.discountAmount > 0) ...[
                            const SizedBox(height: 8),
                            _billRow(
                              'خصم الكوبون (${state.promoCode})',
                              '-${state.discountAmount.toStringAsFixed(2)} ر.س',
                              isDark,
                              color: AppColors.secondary,
                            ),
                          ],
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'الإجمالي النهائي',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                              Text(
                                '${state.total.toStringAsFixed(2)} ر.س',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),

              // ─── Sticky Bottom Checkout Bar ───
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: AppButton(
                    text: 'متابعة الدفع (${state.total.toStringAsFixed(2)} ر.س)',
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: () {
                      _showCheckoutDialog(context, state);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _billRow(String label, String value, bool isDark, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color ??
                (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
          ),
        ),
      ],
    );
  }

  void _showCheckoutDialog(BuildContext context, CartState cartState) {
    final walletCubit = getIt<WalletCubit>();
    final walletBalance = walletCubit.state is WalletLoaded
        ? (walletCubit.state as WalletLoaded).wallet.balance
        : 175.50;
    final canAffordWallet = walletBalance >= cartState.total;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        expand: false,
        builder: (modalContext, scrollController) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'اختر طريقة الدفع',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'المبلغ الإجمالي المطلوب: ${cartState.total.toStringAsFixed(2)} ر.س',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),

              // 1. COD
              _paymentOptionTile(
                title: PaymentMethodType.cashOnDelivery.titleAr,
                subtitle: 'ادفع نقداً للكابتن عند استلام الطلب',
                iconEmoji: PaymentMethodType.cashOnDelivery.iconEmoji,
                badgeText: 'متاح',
                badgeColor: AppColors.success,
                onTap: () {
                  Navigator.pop(ctx);
                  _placeOrder(context, cartState, PaymentMethodType.cashOnDelivery);
                },
              ),

              // 2. Card / Mada
              _paymentOptionTile(
                title: PaymentMethodType.creditCard.titleAr,
                subtitle: 'دفع مشفر وفوري عبر مدى، فيزا، أو ماستركارد',
                iconEmoji: PaymentMethodType.creditCard.iconEmoji,
                badgeText: 'آمن 100%',
                badgeColor: AppColors.info,
                onTap: () {
                  Navigator.pop(ctx);
                  _placeOrder(context, cartState, PaymentMethodType.creditCard);
                },
              ),

              // 3. Apple Pay
              _paymentOptionTile(
                title: PaymentMethodType.applePay.titleAr,
                subtitle: 'دفع فوري سريع بلمسة زر عبر Apple Pay',
                iconEmoji: PaymentMethodType.applePay.iconEmoji,
                badgeText: 'سريع',
                badgeColor: Colors.black,
                onTap: () {
                  Navigator.pop(ctx);
                  _placeOrder(context, cartState, PaymentMethodType.applePay);
                },
              ),

              // 4. Google Pay
              _paymentOptionTile(
                title: PaymentMethodType.googlePay.titleAr,
                subtitle: 'إتمام الدفع عبر محفظة Google Pay',
                iconEmoji: PaymentMethodType.googlePay.iconEmoji,
                onTap: () {
                  Navigator.pop(ctx);
                  _placeOrder(context, cartState, PaymentMethodType.googlePay);
                },
              ),

              // 5. Internal Wallet
              _paymentOptionTile(
                title: PaymentMethodType.internalWallet.titleAr,
                subtitle: canAffordWallet
                    ? 'الرصيد المتاح: ${walletBalance.toStringAsFixed(2)} ر.س (كافٍ ✅)'
                    : 'الرصيد: ${walletBalance.toStringAsFixed(2)} ر.س (غير كافٍ، يتطلب شحن)',
                iconEmoji: PaymentMethodType.internalWallet.iconEmoji,
                badgeText: canAffordWallet ? 'رصيد كافٍ' : 'شحن مطلوب',
                badgeColor: canAffordWallet ? AppColors.success : AppColors.warning,
                onTap: () {
                  if (!canAffordWallet) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'رصيد المحفظة (${walletBalance.toStringAsFixed(2)} ر.س) غير كافٍ لدفع (${cartState.total.toStringAsFixed(2)} ر.س)',
                        ),
                        backgroundColor: AppColors.error,
                        action: SnackBarAction(
                          label: 'شحن الآن',
                          textColor: Colors.white,
                          onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BlocProvider.value(
                                  value: getIt<WalletCubit>(),
                                  child: const WalletScreen(),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                    return;
                  }
                  Navigator.pop(ctx);
                  _placeOrder(context, cartState, PaymentMethodType.internalWallet);
                },
              ),

              // 6. Fawry (Egypt)
              _paymentOptionTile(
                title: PaymentMethodType.fawry.titleAr,
                subtitle: 'الدفع بكود فوري من أي ماكينة أو منفذ معتمد',
                iconEmoji: PaymentMethodType.fawry.iconEmoji,
                badgeText: 'مصر',
                badgeColor: Colors.amber.shade900,
                onTap: () {
                  Navigator.pop(ctx);
                  _placeOrder(context, cartState, PaymentMethodType.fawry);
                },
              ),

              // 7. Paymob & Smart Wallets (Egypt)
              _paymentOptionTile(
                title: PaymentMethodType.paymob.titleAr,
                subtitle: 'فودافون كاش، أورنج كاش، إي آند ومحافظ المحمول',
                iconEmoji: PaymentMethodType.paymob.iconEmoji,
                badgeText: 'محافظ ذكية',
                badgeColor: Colors.deepOrange,
                onTap: () {
                  Navigator.pop(ctx);
                  _placeOrder(context, cartState, PaymentMethodType.paymob);
                },
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paymentOptionTile({
    required String title,
    required String subtitle,
    required String iconEmoji,
    String? badgeText,
    Color? badgeColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: (badgeColor ?? AppColors.primary).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(iconEmoji, style: const TextStyle(fontSize: 22)),
        ),
        title: Row(
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            if (badgeText != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (badgeColor ?? AppColors.primary).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeColor ?? AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  void _placeOrder(
    BuildContext context,
    CartState cartState,
    PaymentMethodType paymentMethod,
  ) {
    final orderId = const Uuid().v4();
    final orderNumber = '#${(1000 + DateTime.now().millisecond + (DateTime.now().second * 10))}';

    // 1. If wallet payment, deduct balance
    if (paymentMethod == PaymentMethodType.internalWallet) {
      getIt<WalletCubit>().deductForOrder(cartState.total, orderNumber);
    }

    // 2. Map items to OrderItemEntity
    final orderItems = cartState.items.map((item) {
      return OrderItemEntity(
        id: const Uuid().v4(),
        menuItemId: item.menuItem.id,
        name: item.menuItem.name,
        quantity: item.quantity,
        unitPrice: item.unitPrice,
        totalPrice: item.totalPrice,
        selectedOptionName: item.selectedOption?.name,
        selectedAddonsNames: item.selectedAddons.map((a) => a.name).toList(),
        specialInstructions: item.specialInstructions,
      );
    }).toList();

    // 3. Construct OrderEntity
    final authUser = Supabase.instance.client.auth.currentUser;
    final currentUserId = authUser?.id ?? '';
    final currentUserName = (authUser?.userMetadata?['full_name'] as String?)?.isNotEmpty == true
        ? authUser!.userMetadata!['full_name'] as String
        : 'سارة عبد الله';
    final currentUserPhone = (authUser?.userMetadata?['phone'] as String?)?.isNotEmpty == true
        ? authUser!.userMetadata!['phone'] as String
        : '+966 50 123 4567';

    final newOrder = OrderEntity(
      id: orderId,
      orderNumber: orderNumber,
      customerId: currentUserId,
      customerName: currentUserName,
      customerPhone: currentUserPhone,
      deliveryAddress: 'حي النرجس، شارع أنس بن مالك، الرياض',
      items: orderItems,
      status: OrderStatus.pending,
      subtotal: cartState.subtotal,
      deliveryFee: cartState.calculatedDeliveryFee,
      tax: cartState.calculatedTax,
      total: cartState.total,
      paymentMethod: paymentMethod.titleAr,
      paymentStatus: paymentMethod == PaymentMethodType.cashOnDelivery ? 'unpaid' : 'paid',
      driverName: 'كابتن أحمد سامي',
      driverPhone: '+966 55 987 6543',
      estimatedDeliveryMinutes: 28,
      createdAt: DateTime.now(),
    );

    // 4. Dispatch create order
    try {
      context.read<OrdersCubit>().createOrder(newOrder);
    } catch (_) {
      getIt<OrdersCubit>().createOrder(newOrder);
    }

    // 5. Add Loyalty points reward (e.g. 2 points per 1 SAR)
    final pointsEarned = (cartState.total * 2).round();
    getIt<LoyaltyCubit>().addPoints(pointsEarned);

    // 6. Push notification
    getIt<NotificationsCubit>().addNotification(
      title: 'تم استلام طلبك $orderNumber بنجاح! 🎉',
      body: 'طلبك بقيمة ${cartState.total.toStringAsFixed(2)} ر.س قيد التحضير في المطبخ الآن.',
      type: NotificationType.orderStatus,
    );

    // 7. Clear cart
    context.read<CartCubit>().clearCart();

    // 8. Show confirmation dialog with direct Live GPS Tracking shortcut
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 58,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'تم استلام طلبك بنجاح!',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'رقم الطلب: $orderNumber',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🎁', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    'ربحت $pointsEarned نقطة ولاء جديدة!',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'طريقة الدفع: ${paymentMethod.titleAr}\nوقت التوصيل التقديري: 25 - 35 دقيقة',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 20),

            // Live tracking button
            AppButton(
              text: 'تتبع الطلب ومسار الكابتن 🛵🗺️',
              icon: Icons.navigation_rounded,
              onPressed: () {
                Navigator.pop(ctx);
                final ordersCubit = () {
                  try {
                    return context.read<OrdersCubit>();
                  } catch (_) {
                    return null;
                  }
                }();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ordersCubit != null
                        ? BlocProvider.value(
                            value: ordersCubit,
                            child: LiveOrderTrackingScreen(order: newOrder),
                          )
                        : BlocProvider(
                            create: (_) => getIt<OrdersCubit>()
                              ..loadOrders()
                              ..startListeningToRealtimeOrders(),
                            child: LiveOrderTrackingScreen(order: newOrder),
                          ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('العودة للرئيسية'),
            ),
          ],
        ),
      ),
    );
  }
}
