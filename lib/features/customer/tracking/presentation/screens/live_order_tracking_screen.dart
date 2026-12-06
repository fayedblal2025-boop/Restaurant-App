import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/di/injection.dart';
import 'package:restaurant_app/features/customer/orders/domain/entities/order_entity.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_cubit.dart';
import 'package:restaurant_app/features/customer/orders/presentation/cubits/orders_state.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';

/// شاشة التتبع المباشر للطلب والمندوب مع الخريطة التفاعلية والوقت المتوقع (Live ETA)
class LiveOrderTrackingScreen extends StatelessWidget {
  final OrderEntity order;

  const LiveOrderTrackingScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    OrdersCubit? existingCubit;
    try {
      existingCubit = context.read<OrdersCubit>();
    } catch (_) {
      existingCubit = null;
    }

    if (existingCubit != null) {
      return _LiveOrderTrackingScreenView(order: order);
    }

    return BlocProvider(
      create: (_) => getIt<OrdersCubit>()
        ..loadOrders()
        ..startListeningToRealtimeOrders(),
      child: _LiveOrderTrackingScreenView(order: order),
    );
  }
}

class _LiveOrderTrackingScreenView extends StatefulWidget {
  final OrderEntity order;

  const _LiveOrderTrackingScreenView({required this.order});

  @override
  State<_LiveOrderTrackingScreenView> createState() => _LiveOrderTrackingScreenViewState();
}

class _LiveOrderTrackingScreenViewState extends State<_LiveOrderTrackingScreenView>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  Timer? _etaTimer;
  int _remainingMinutes = 14;
  double _driverProgress = 0.45; // 0.0 at restaurant -> 1.0 at customer

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Simulate ETA countdown and driver movement
    _etaTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          if (_driverProgress < 0.95) {
            _driverProgress += 0.05;
          }
          if (_remainingMinutes > 2) {
            _remainingMinutes--;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _etaTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Listen to real-time updates for this order
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        OrderEntity currentOrder = widget.order;
        if (state is OrdersLoaded) {
          final found = state.orders.where((o) => o.id == widget.order.id);
          if (found.isNotEmpty) {
            currentOrder = found.first;
          }
        }

        final isDelivered = currentOrder.status == OrderStatus.delivered;
        final isOnTheWay = currentOrder.status == OrderStatus.onTheWay;

        return Scaffold(
          backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
          appBar: AppBar(
            title: Text(
              'تتبع الطلب ${currentOrder.orderNumber.isNotEmpty ? currentOrder.orderNumber : "#${currentOrder.id.substring(0, 6)}"}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: 'مشاركة رابط التتبع',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم نسخ رابط التتبع الحي إلى الحافظة 📋'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Status & Live ETA Header Card ───
                FadeInDown(
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: isDelivered
                          ? const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)])
                          : AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (isDelivered ? Colors.green : AppColors.primary).withValues(alpha: 0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ScaleTransition(
                          scale: _pulseAnimation,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isDelivered
                                  ? Icons.check_circle_rounded
                                  : (isOnTheWay ? Icons.delivery_dining_rounded : Icons.soup_kitchen_rounded),
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isDelivered
                                    ? 'تم تسليم الطلب بنجاح! بالهناء والعافية 🎉'
                                    : (isOnTheWay
                                        ? 'المندوب في الطريق إليك الآن 🛵'
                                        : 'يتم تحضير طلبك بعناية في المطبخ 👨‍🍳'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isDelivered
                                    ? 'شكراً لاختيارك مطعمنا، نتمنى لك وجبة شهية'
                                    : 'الوقت المتوقع للوصول: حوالي $_remainingMinutes دقيقة',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // ─── Interactive Real-Time Map Navigation ───
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        // Map Background Canvas
                        Container(
                          color: isDark ? const Color(0xFF1B2631) : const Color(0xFFE5EFF9),
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _LiveRoutePainter(
                              progress: isDelivered ? 1.0 : _driverProgress,
                              isDark: isDark,
                            ),
                          ),
                        ),

                        // Map Controls Overlay
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.black87 : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.satellite_alt_rounded, size: 14, color: AppColors.info),
                                SizedBox(width: 4),
                                Text('تتبع عبر الأقمار الصناعية (GPS)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),

                        // Distance Badge
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.near_me_rounded, color: Colors.white, size: 14),
                                const SizedBox(width: 6),
                                Text(
                                  isDelivered ? 'تم الوصول' : '${((1.0 - _driverProgress) * 4.5).toStringAsFixed(1)} كم متبقية',
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // ─── Driver Info Card (when dispatched) ───
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 26,
                            backgroundColor: AppColors.secondary,
                            child: Icon(Icons.person, color: Colors.white, size: 30),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'كابتن التوصيل: سعد القحطاني',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded, size: 16, color: AppColors.accent),
                                    const SizedBox(width: 4),
                                    const Text('4.96 ⭐', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                    const SizedBox(width: 8),
                                    Text('• دراجة هوندا (أ ب ج 4455)', style: TextStyle(fontSize: 12, color: isDark ? AppColors.textHintDark : AppColors.textHintLight)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.phone, size: 16, color: AppColors.success),
                              label: const Text('اتصال مباشر', style: TextStyle(color: AppColors.success)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.success),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('جاري الاتصال بالكابتن... 📞'), behavior: SnackBarBehavior.floating),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16, color: AppColors.info),
                              label: const Text('محادثة فورية', style: TextStyle(color: AppColors.info)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.info),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('فتح المحادثة الفورية مع الكابتن 💬'), behavior: SnackBarBehavior.floating),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // ─── Step-by-Step Status Timeline ───
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('مراحل تحضير وتوصيل الطلب', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      _timelineStep(
                        title: 'تم استلام الطلب وتأكيده',
                        subtitle: 'تم إرسال الطلب إلى طاقم المطبخ',
                        isCompleted: true,
                        isActive: currentOrder.status == OrderStatus.pending,
                        isDark: isDark,
                      ),
                      _timelineStep(
                        title: 'جاري الطهي والتحضير',
                        subtitle: 'يتم تجهيز المكونات والأطباق طازجة',
                        isCompleted: currentOrder.status != OrderStatus.pending && currentOrder.status != OrderStatus.accepted,
                        isActive: currentOrder.status == OrderStatus.preparing,
                        isDark: isDark,
                      ),
                      _timelineStep(
                        title: 'تم تجهيز الوجبة وتغليفها',
                        subtitle: 'الطلب جاهز وبانتظار استلام المندوب',
                        isCompleted: currentOrder.status == OrderStatus.pickedUp || currentOrder.status == OrderStatus.onTheWay || isDelivered,
                        isActive: currentOrder.status == OrderStatus.ready,
                        isDark: isDark,
                      ),
                      _timelineStep(
                        title: 'المندوب في الطريق للعنوان',
                        subtitle: currentOrder.deliveryAddress,
                        isCompleted: isDelivered,
                        isActive: currentOrder.status == OrderStatus.onTheWay,
                        isDark: isDark,
                      ),
                      _timelineStep(
                        title: 'تم التسليم للباب بنجاح',
                        subtitle: 'بالهناء والشفاء! نرجو أن تنال الوجبة إعجابكم',
                        isCompleted: isDelivered,
                        isActive: isDelivered,
                        isDark: isDark,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // ─── Receipt Summary ───
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('تفاصيل الأصناف والفاتورة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      const Divider(height: 20),
                      ...currentOrder.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Text('${item.quantity}x', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                              const SizedBox(width: 8),
                              Expanded(child: Text(item.name)),
                              Text('${item.totalPrice.toStringAsFixed(2)} ر.س', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        );
                      }),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('الإجمالي المدفوع:', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('${currentOrder.total.toStringAsFixed(2)} ر.س', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _timelineStep({
    required String title,
    required String subtitle,
    required bool isCompleted,
    required bool isActive,
    required bool isDark,
    bool isLast = false,
  }) {
    final color = isCompleted ? AppColors.success : (isActive ? AppColors.secondary : (isDark ? AppColors.borderDark : AppColors.borderLight));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isCompleted ? AppColors.success : (isActive ? AppColors.secondary : Colors.transparent),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : (isActive ? const Center(child: CircleAvatar(radius: 3, backgroundColor: Colors.white)) : null),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 38,
                color: isCompleted ? AppColors.success : (isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive || isCompleted ? FontWeight.bold : FontWeight.normal,
                  color: isCompleted
                      ? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)
                      : (isActive ? AppColors.secondary : AppColors.textHintLight),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: isDark ? AppColors.textHintDark : AppColors.textHintLight),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ],
    );
  }
}

/// Custom painter to draw interactive route path, restaurant origin, moving driver bike, and customer house
class _LiveRoutePainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _LiveRoutePainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw road grid lines
    final gridPaint = Paint()
      ..color = isDark ? const Color(0xFF263545) : const Color(0xFFD6E4F0)
      ..strokeWidth = 1.0;

    for (double i = 0; i < size.width; i += 30) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double i = 0; i < size.height; i += 30) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }

    // 2. Define route start (Restaurant) and end (Customer)
    final pStart = Offset(size.width * 0.15, size.height * 0.75);
    final pMid1 = Offset(size.width * 0.35, size.height * 0.25);
    final pMid2 = Offset(size.width * 0.65, size.height * 0.75);
    final pEnd = Offset(size.width * 0.85, size.height * 0.25);

    final path = Path()
      ..moveTo(pStart.dx, pStart.dy)
      ..cubicTo(pMid1.dx, pMid1.dy, pMid2.dx, pMid2.dy, pEnd.dx, pEnd.dy);

    // 3. Draw full route road
    final roadPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, roadPaint);

    // 4. Draw completed active route road
    final activePaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    // Approximate driver position on path
    final metric = path.computeMetrics().first;
    final extractPath = metric.extractPath(0.0, metric.length * progress);
    canvas.drawPath(extractPath, activePaint);

    // 5. Draw Restaurant Origin Pin
    final restPaint = Paint()..color = AppColors.primary;
    canvas.drawCircle(pStart, 10, restPaint);
    canvas.drawCircle(pStart, 14, restPaint..color = AppColors.primary.withValues(alpha: 0.3));

    // 6. Draw Customer Destination Pin
    final custPaint = Paint()..color = AppColors.success;
    canvas.drawCircle(pEnd, 10, custPaint);
    canvas.drawCircle(pEnd, 14, custPaint..color = AppColors.success.withValues(alpha: 0.3));

    // 7. Draw Driver Position Marker
    final driverTangent = metric.getTangentForOffset(metric.length * progress);
    if (driverTangent != null) {
      final driverPos = driverTangent.position;
      final driverMarkerPaint = Paint()..color = Colors.amber;
      canvas.drawCircle(driverPos, 12, driverMarkerPaint);
      canvas.drawCircle(driverPos, 16, driverMarkerPaint..color = Colors.amber.withValues(alpha: 0.3));
    }
  }

  @override
  bool shouldRepaint(covariant _LiveRoutePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
