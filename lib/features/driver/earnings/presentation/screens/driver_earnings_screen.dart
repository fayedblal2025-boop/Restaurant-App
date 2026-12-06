import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';

class DriverEarningTransaction {
  final String id;
  final String orderNumber;
  final String time;
  final double deliveryFee;
  final double tip;
  final String status;

  double get total => deliveryFee + tip;

  const DriverEarningTransaction({
    required this.id,
    required this.orderNumber,
    required this.time,
    required this.deliveryFee,
    required this.tip,
    this.status = 'مكتمل ومودع',
  });
}

/// شاشة سجل وأرباح كابتن التوصيل (Driver Earnings & Wallet)
class DriverEarningsScreen extends StatefulWidget {
  const DriverEarningsScreen({super.key});

  @override
  State<DriverEarningsScreen> createState() => _DriverEarningsScreenState();
}

class _DriverEarningsScreenState extends State<DriverEarningsScreen> {
  int _selectedPeriodIndex = 0; // 0: اليوم, 1: الأسبوع, 2: الشهر
  double _walletBalance = 430.50;

  final List<DriverEarningTransaction> _transactions = const [
    DriverEarningTransaction(
      id: 'tx-1',
      orderNumber: '#9821',
      time: 'اليوم، 10:45 م',
      deliveryFee: 18.0,
      tip: 5.0,
    ),
    DriverEarningTransaction(
      id: 'tx-2',
      orderNumber: '#9818',
      time: 'اليوم، 09:12 م',
      deliveryFee: 22.0,
      tip: 10.0,
    ),
    DriverEarningTransaction(
      id: 'tx-3',
      orderNumber: '#9810',
      time: 'اليوم، 07:30 م',
      deliveryFee: 16.5,
      tip: 0.0,
    ),
    DriverEarningTransaction(
      id: 'tx-4',
      orderNumber: '#9795',
      time: 'أمس، 11:20 م',
      deliveryFee: 25.0,
      tip: 7.5,
    ),
    DriverEarningTransaction(
      id: 'tx-5',
      orderNumber: '#9788',
      time: 'أمس، 08:45 م',
      deliveryFee: 20.0,
      tip: 5.0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('سجل الأرباح والمحفظة'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Main Wallet Card
            FadeInDown(
              duration: const Duration(milliseconds: 300),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'الرصيد المتاح للتحويل',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.account_balance_wallet_rounded,
                                  color: Colors.white, size: 14),
                              SizedBox(width: 4),
                              Text('كابتن معتمد',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          _walletBalance.toStringAsFixed(2),
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'ر.س',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.outbox_rounded, size: 18),
                            label: const Text(
                              'سحب الرصيد للبنك',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            onPressed: () => _showPayoutBottomSheet(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Period Selector
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  _buildPeriodTab(0, 'اليوم'),
                  _buildPeriodTab(1, 'هذا الأسبوع'),
                  _buildPeriodTab(2, 'هذا الشهر'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Key Metrics Grid
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'عدد المشاوير',
                    value: '18 مشوار',
                    icon: Icons.two_wheeler_rounded,
                    color: AppColors.primary,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    title: 'إكراميات (Tips)',
                    value: '65.0 ر.س',
                    icon: Icons.volunteer_activism_rounded,
                    color: AppColors.success,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    title: 'متوسط المشوار',
                    value: '23.9 ر.س',
                    icon: Icons.analytics_rounded,
                    color: AppColors.secondary,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Trips Earnings
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'تفاصيل المشاوير الأخيرة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('عرض الكل'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: _transactions.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final tx = _transactions[index];
                return FadeInUp(
                  duration: Duration(milliseconds: 200 + (index * 40)),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? Colors.white10 : Colors.grey.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.success,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'مشوار طلب ${tx.orderNumber}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${tx.time} • ${tx.status}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '+${tx.total.toStringAsFixed(1)} ر.س',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: AppColors.success,
                              ),
                            ),
                            if (tx.tip > 0)
                              Text(
                                '(إكرامية ${tx.tip.toStringAsFixed(0)} ر.س)',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.grey.shade600,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodTab(int index, String label) {
    final isSelected = _selectedPeriodIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPeriodIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white60 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  void _showPayoutBottomSheet(BuildContext context) {
    final amountCtrl =
        TextEditingController(text: _walletBalance.toStringAsFixed(0));
    final ibanCtrl = TextEditingController(text: 'SA0380000000608010167519');
    String selectedBank = 'مصرف الراجحي';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'طلب سحب الأرباح للحساب البنكي',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'الرصيد المتاح حالياً: ${_walletBalance.toStringAsFixed(2)} ر.س',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedBank,
                  decoration: const InputDecoration(
                    labelText: 'اختر البنك المستفيد',
                    prefixIcon: Icon(Icons.account_balance_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'مصرف الراجحي', child: Text('مصرف الراجحي')),
                    DropdownMenuItem(
                        value: 'البنك الأهلي السعودي (SNB)',
                        child: Text('البنك الأهلي السعودي (SNB)')),
                    DropdownMenuItem(
                        value: 'بنك الرياض', child: Text('بنك الرياض')),
                    DropdownMenuItem(
                        value: 'مصرف الإنماء', child: Text('مصرف الإنماء')),
                  ],
                  onChanged: (val) {
                    if (val != null) selectedBank = val;
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ibanCtrl,
                  decoration: const InputDecoration(
                    labelText: 'رقم الآيبان (IBAN)',
                    prefixIcon: Icon(Icons.credit_card_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'المبلغ المطلوب سحبه (ر.س)',
                    prefixIcon: Icon(Icons.payments_rounded),
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'تأكيد إرسال طلب التحويل',
                  icon: Icons.check_circle_rounded,
                  onPressed: () {
                    final enteredAmount =
                        double.tryParse(amountCtrl.text.trim()) ?? 0;
                    if (enteredAmount <= 0 ||
                        enteredAmount > _walletBalance) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('يرجى إدخال مبلغ صحيح ضمن رصيدك المتاح'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      return;
                    }

                    setState(() {
                      _walletBalance -= enteredAmount;
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'تم استلام طلب سحب $enteredAmount ر.س وسيتم تحويله لحسابك خلال 24 ساعة 🏦'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
