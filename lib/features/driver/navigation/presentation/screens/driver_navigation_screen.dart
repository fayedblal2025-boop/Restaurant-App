import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';

/// شاشة التوجيه والخرائط المباشرة لكابتن التوصيل (Driver Live Navigation)
class DriverNavigationScreen extends StatefulWidget {
  final String orderId;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String? deliveryNotes;

  const DriverNavigationScreen({
    super.key,
    this.orderId = 'ORD-2026-9821',
    this.customerName = 'سارة محمد',
    this.customerPhone = '+966 55 123 4567',
    this.deliveryAddress = 'حي الياسمين، شارع أنس بن مالك، مبنى 14',
    this.deliveryNotes = 'يرجى رن جرس الشقة رقم 4B والدخول من البوابة الشرقية',
  });

  @override
  State<DriverNavigationScreen> createState() => _DriverNavigationScreenState();
}

class _DriverNavigationScreenState extends State<DriverNavigationScreen> {
  bool _isMuted = false;
  final double _remainingKm = 2.4;
  final int _remainingMinutes = 8;
  final String _currentStepInstruction =
      'بعد 250 متر: انعطف يميناً إلى طريق أنس بن مالك';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Stack(
        children: [
          // ─── Simulated High-End Map Background ───
          Positioned.fill(
            child: _buildSimulatedMap(isDark),
          ),

          // ─── Top Bar & Navigation Turn-by-Turn Card ───
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  // App Bar Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            isDark ? Colors.black87 : Colors.white,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded,
                              size: 18),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceDark.withValues(alpha: 0.9)
                              : Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.navigation_rounded,
                                color: AppColors.primary, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'ملاحة حية (${widget.orderId})',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor:
                            isDark ? Colors.black87 : Colors.white,
                        child: IconButton(
                          icon: Icon(
                            _isMuted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            color: _isMuted ? Colors.grey : AppColors.secondary,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() => _isMuted = !_isMuted);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  _isMuted
                                      ? 'تم كتم التوجيه الصوتي 🔇'
                                      : 'تم تفعيل التوجيه الصوتي 🔊',
                                ),
                                duration: const Duration(seconds: 1),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Turn-by-Turn Instruction Banner
                  FadeInDown(
                    duration: const Duration(milliseconds: 400),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.turn_right_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _currentStepInstruction,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'الوجهة: موقع العميل المباشر',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Recenter GPS Button ───
          Positioned(
            right: 16,
            bottom: 270,
            child: FloatingActionButton.small(
              heroTag: 'recenter_gps',
              backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
              foregroundColor: AppColors.primary,
              child: const Icon(Icons.my_location_rounded),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تمت إعادة المحاذاة إلى موقعك الحالي 🎯'),
                    duration: Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ),

          // ─── Bottom Navigation & Delivery Details Card ───
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FadeInUp(
              duration: const Duration(milliseconds: 400),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Pull Indicator
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white24 : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ETA & Distance Stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            label: 'الوقت المتبقي',
                            value: '$_remainingMinutes دقيقة',
                            icon: Icons.access_time_filled_rounded,
                            color: AppColors.secondary,
                          ),
                          Container(
                            height: 35,
                            width: 1,
                            color:
                                isDark ? Colors.white12 : Colors.grey.shade300,
                          ),
                          _buildStatItem(
                            label: 'المسافة المتبقية',
                            value: '$_remainingKm كم',
                            icon: Icons.alt_route_rounded,
                            color: AppColors.primary,
                          ),
                          Container(
                            height: 35,
                            width: 1,
                            color:
                                isDark ? Colors.white12 : Colors.grey.shade300,
                          ),
                          _buildStatItem(
                            label: 'السرعة الحالية',
                            value: '45 كم/س',
                            icon: Icons.speed_rounded,
                            color: AppColors.success,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 12),

                      // Customer Info and Destination
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.primaryLight,
                            child: Icon(Icons.person_rounded,
                                color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.customerName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  widget.deliveryAddress,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.grey.shade600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  AppColors.success.withValues(alpha: 0.15),
                            ),
                            icon: const Icon(Icons.phone_rounded,
                                color: AppColors.success),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'الاتصال بالعميل: ${widget.customerPhone}'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  AppColors.secondary.withValues(alpha: 0.15),
                            ),
                            icon: const Icon(Icons.chat_bubble_rounded,
                                color: AppColors.secondary),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('فتح المحادثة الفورية مع العميل'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                          ),
                        ],
                      ),

                      if (widget.deliveryNotes != null &&
                          widget.deliveryNotes!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline_rounded,
                                  size: 16, color: AppColors.secondaryDark),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'ملاحظة: ${widget.deliveryNotes}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Action Button
                      AppButton(
                        text: 'تحديث حالة التوصيل (وصلت للعميل)',
                        icon: Icons.check_circle_outline_rounded,
                        onPressed: () {
                          Navigator.pop(context, 'arrived');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildSimulatedMap(bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF1E232A) : const Color(0xFFE8ECEF),
      child: CustomPaint(
        painter: _MapRoutePainter(isDark: isDark),
      ),
    );
  }
}

class _MapRoutePainter extends CustomPainter {
  final bool isDark;

  _MapRoutePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04)
      ..strokeWidth = 1.0;

    // Draw background city grid
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }

    // Draw Route Path
    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final routeGlowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.3)
      ..strokeWidth = 12.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(size.width * 0.25, size.height * 0.7);
    path.lineTo(size.width * 0.35, size.height * 0.55);
    path.lineTo(size.width * 0.65, size.height * 0.45);
    path.lineTo(size.width * 0.75, size.height * 0.25);

    canvas.drawPath(path, routeGlowPaint);
    canvas.drawPath(path, routePaint);

    // Driver Current Position Marker
    final driverPos = Offset(size.width * 0.35, size.height * 0.55);
    final driverCircle = Paint()..color = AppColors.secondary;
    canvas.drawCircle(driverPos, 14, driverCircle);
    final driverCenter = Paint()..color = Colors.white;
    canvas.drawCircle(driverPos, 6, driverCenter);

    // Destination Marker
    final destPos = Offset(size.width * 0.75, size.height * 0.25);
    final destCircle = Paint()..color = AppColors.success;
    canvas.drawCircle(destPos, 16, destCircle);
    final destCenter = Paint()..color = Colors.white;
    canvas.drawCircle(destPos, 6, destCenter);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
