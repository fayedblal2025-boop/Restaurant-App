import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/shared/enums/order_status.dart';

/// شاشة تحديث حالة التوصيل وخطوات التسليم للكابتن (Delivery Status Update)
class DeliveryStatusUpdateScreen extends StatefulWidget {
  final String orderId;
  final String orderNumber;
  final OrderStatus currentStatus;
  final double orderTotal;
  final bool isCashOnDelivery;

  const DeliveryStatusUpdateScreen({
    super.key,
    this.orderId = 'ORD-2026-9821',
    this.orderNumber = '#9821',
    this.currentStatus = OrderStatus.onTheWay,
    this.orderTotal = 145.0,
    this.isCashOnDelivery = true,
  });

  @override
  State<DeliveryStatusUpdateScreen> createState() =>
      _DeliveryStatusUpdateScreenState();
}

class _DeliveryStatusUpdateScreenState
    extends State<DeliveryStatusUpdateScreen> {
  late OrderStatus _status;
  final TextEditingController _otpController = TextEditingController();
  bool _collectedCash = false;

  final List<OrderStatus> _steps = const [
    OrderStatus.accepted,
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.pickedUp,
    OrderStatus.onTheWay,
    OrderStatus.delivered,
  ];

  @override
  void initState() {
    super.initState();
    _status = widget.currentStatus;
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  String _getStatusTitle(OrderStatus status) {
    switch (status) {
      case OrderStatus.accepted:
        return 'قبول الطلب والتوجه للمطعم';
      case OrderStatus.preparing:
        return 'الطلب قيد التحضير في المطبخ';
      case OrderStatus.ready:
        return 'جاهز للاستلام بالمطعم';
      case OrderStatus.pickedUp:
        return 'تم استلام الطلب من المطعم';
      case OrderStatus.onTheWay:
        return 'جاري التوصيل وفي الطريق للعميل';
      case OrderStatus.delivered:
        return 'تم تسليم الطلب للعميل بنجاح';
      case OrderStatus.cancelled:
        return 'طلب ملغي';
      default:
        return status.arabicName;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text('تحديث حالة الطلب ${widget.orderNumber}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current Status Banner
            FadeInDown(
              duration: const Duration(milliseconds: 300),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primaryDark,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delivery_dining_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الحالة الحالية للشحنة',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getStatusTitle(_status),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Timeline Steps
            Text(
              'مراحل مسار التوصيل',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.white10 : Colors.grey.shade200,
                ),
              ),
              child: Column(
                children: List.generate(_steps.length, (index) {
                  final step = _steps[index];
                  final isCurrent = step == _status;
                  final isDone = _steps.indexOf(_status) >= index;

                  return _buildTimelineStep(
                    title: _getStatusTitle(step),
                    isDone: isDone,
                    isCurrent: isCurrent,
                    isLast: index == _steps.length - 1,
                    isDark: isDark,
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),

            // COD (Cash on delivery) prompt if applicable
            if (widget.isCashOnDelivery &&
                _status == OrderStatus.onTheWay) ...[
              FadeIn(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.payments_rounded,
                          color: AppColors.secondaryDark, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'الدفع عند الاستلام (كاش)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'المبلغ المطلوب تحصيله: ${widget.orderTotal} ر.س',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.secondaryDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Checkbox(
                        value: _collectedCash,
                        activeColor: AppColors.success,
                        onChanged: (val) {
                          setState(() => _collectedCash = val ?? false);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // OTP Delivery Verification Section when arriving to deliver
            if (_status == OrderStatus.onTheWay) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Colors.white10 : Colors.grey.shade200,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.verified_user_rounded,
                            color: AppColors.primary, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'رمز تأكيد الاستلام من العميل (OTP)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'اطلب من العميل تزويدك بالرمز المكون من 4 أرقام لتأكيد التسليم:',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        letterSpacing: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        hintText: '••••',
                        counterText: '',
                        filled: true,
                        fillColor:
                            isDark ? AppColors.backgroundDark : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Main Action Button
            _buildActionButton(),

            const SizedBox(height: 14),

            // Report issue button
            OutlinedButton.icon(
              icon: const Icon(Icons.report_problem_rounded,
                  color: AppColors.error, size: 18),
              label: const Text(
                'الإبلاغ عن مشكلة في التوصيل',
                style: TextStyle(color: AppColors.error),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _showReportIssueDialog(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep({
    required String title,
    required bool isDone,
    required bool isCurrent,
    required bool isLast,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? AppColors.success
                    : (isCurrent
                        ? AppColors.primary
                        : (isDark ? Colors.white12 : Colors.grey.shade300)),
              ),
              child: Icon(
                isDone ? Icons.check_rounded : Icons.circle,
                color: Colors.white,
                size: isDone ? 16 : 8,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: isDone
                    ? AppColors.success
                    : (isDark ? Colors.white12 : Colors.grey.shade300),
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight:
                    isCurrent ? FontWeight.bold : FontWeight.w500,
                color: isDone || isCurrent
                    ? (isDark ? Colors.white : Colors.black87)
                    : (isDark ? Colors.white38 : Colors.grey.shade500),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    switch (_status) {
      case OrderStatus.ready:
        return AppButton(
          text: 'تم استلام الطلب من المطعم والانطلاق 🚀',
          icon: Icons.storefront_rounded,
          onPressed: () {
            setState(() => _status = OrderStatus.onTheWay);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم تأكيد الاستلام، العميل يترقب وصولك الآن!'),
                backgroundColor: AppColors.primary,
              ),
            );
          },
        );

      case OrderStatus.onTheWay:
        return AppButton(
          text: 'تأكيد تسليم الطلب للعميل ✅',
          icon: Icons.task_alt_rounded,
          onPressed: () {
            if (widget.isCashOnDelivery && !_collectedCash) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('يرجى تأكيد تحصيل المبلغ النقدي أولاً 💵'),
                  backgroundColor: AppColors.error,
                ),
              );
              return;
            }

            if (_otpController.text.trim().length != 4) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('يرجى إدخال رمز التحقق المكون من 4 أرقام 🔑'),
                  backgroundColor: AppColors.error,
                ),
              );
              return;
            }

            setState(() => _status = OrderStatus.delivered);
            Navigator.pop(context, OrderStatus.delivered);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم إنهاء المشوار وتسليم الطلب بنجاح! رائع 🌟'),
                backgroundColor: AppColors.success,
              ),
            );
          },
        );

      case OrderStatus.delivered:
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Text(
              'الطلب مكتمل ومسلّم للعميل',
              style: TextStyle(
                color: AppColors.success,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        );

      default:
        return AppButton(
          text: 'تحديث الحالة للمرحلة التالية',
          onPressed: () {
            setState(() => _status = OrderStatus.ready);
          },
        );
    }
  }

  void _showReportIssueDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'ما هي المشكلة التي تواجهها؟',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.phone_missed_rounded,
                    color: AppColors.secondary),
                title: const Text('العميل لا يجيب على الاتصالات'),
                onTap: () {
                  Navigator.pop(ctx);
                  _notifySupport('العميل لا يجيب على الاتصالات');
                },
              ),
              ListTile(
                leading: const Icon(Icons.wrong_location_rounded,
                    color: AppColors.secondary),
                title: const Text('العنوان المسجل غير دقيق أو غير واضح'),
                onTap: () {
                  Navigator.pop(ctx);
                  _notifySupport('العنوان المسجل غير دقيق');
                },
              ),
              ListTile(
                leading: const Icon(Icons.traffic_rounded,
                    color: AppColors.secondary),
                title: const Text('ازدحام شديد / عطل طارئ بالمركبة'),
                onTap: () {
                  Navigator.pop(ctx);
                  _notifySupport('عطل طارئ أو ازدحام شديد');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _notifySupport(String reason) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم إرسال بلاغك للدعم الفني للمطعم: $reason'),
        backgroundColor: AppColors.secondary,
      ),
    );
  }
}
