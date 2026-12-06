import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class AvailableDriver {
  final String id;
  final String name;
  final String phone;
  final double rating;
  final String vehicle;
  final bool isAvailable;

  const AvailableDriver({
    required this.id,
    required this.name,
    required this.phone,
    required this.rating,
    required this.vehicle,
    this.isAvailable = true,
  });
}

/// شاشة توجيه وتعيين المناديب للطلبات (Driver Assignment)
class DriverAssignmentScreen extends StatefulWidget {
  final String? orderId;
  final String? orderNumber;

  const DriverAssignmentScreen({super.key, this.orderId, this.orderNumber});

  @override
  State<DriverAssignmentScreen> createState() => _DriverAssignmentScreenState();
}

class _DriverAssignmentScreenState extends State<DriverAssignmentScreen> {
  final SupabaseClient _client = Supabase.instance.client;
  bool _isLoading = false;

  static const List<AvailableDriver> _fallbackDrivers = [
    AvailableDriver(
      id: 'f0000000-0000-0000-0000-000000000003',
      name: 'كابتن أحمد سامي',
      phone: '+966 55 987 6543',
      rating: 4.95,
      vehicle: 'دراجة نارية (هوندا 2023)',
      isAvailable: true,
    ),
    AvailableDriver(
      id: '26d6fc95-2a79-422e-9f34-ca2c43089d9a',
      name: 'كابتن خالد العنزي',
      phone: '01010101011',
      rating: 4.88,
      vehicle: 'سيارة تويوتا يارس',
      isAvailable: true,
    ),
  ];

  final List<AvailableDriver> _drivers = [];
  String? _selectedDriverId;

  @override
  void initState() {
    super.initState();
    _loadDrivers();
  }

  Future<void> _loadDrivers() async {
    setState(() => _isLoading = true);
    try {
      final rows = await _client
          .from('profiles')
          .select('id, full_name, phone')
          .eq('role', 'driver')
          .order('created_at', ascending: false);

      final list = (rows as List<dynamic>).map((r) {
        return AvailableDriver(
          id: r['id'] as String,
          name: r['full_name'] as String? ?? 'كابتن توصيل',
          phone: r['phone'] as String? ?? '',
          rating: 4.9,
          vehicle: 'دراجة نارية مجهزة',
          isAvailable: true,
        );
      }).toList();

      if (mounted) {
        setState(() {
          _drivers.clear();
          _drivers.addAll(list.isNotEmpty ? list : _fallbackDrivers);
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          if (_drivers.isEmpty) _drivers.addAll(_fallbackDrivers);
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(
          widget.orderNumber != null
              ? 'تعيين مندوب للطلب ${widget.orderNumber}'
              : 'توجيه وتعيين المناديب',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadDrivers,
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(
                  backgroundColor: Colors.transparent,
                  color: AppColors.primary,
                  minHeight: 2,
                ),
              ),
            FadeInDown(
            duration: const Duration(milliseconds: 400),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'اختر كابتن التوصيل الأنسب والمتاح في النطاق الجغرافي للمطعم.',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          ..._drivers.map((driver) {
            final isSelected = _selectedDriverId == driver.id;
            return FadeInUp(
              duration: const Duration(milliseconds: 500),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : AppColors.cardLight,
                  borderRadius: BorderRadius.circular(16),
                  border: isSelected
                      ? Border.all(color: AppColors.primary, width: 2)
                      : Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: driver.isAvailable
                        ? AppColors.success.withValues(alpha: 0.15)
                        : Colors.grey.withValues(alpha: 0.15),
                    child: Icon(
                      Icons.two_wheeler_rounded,
                      color: driver.isAvailable ? AppColors.success : Colors.grey,
                    ),
                  ),
                  title: Row(
                    children: [
                      Text(driver.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: driver.isAvailable
                              ? AppColors.success.withValues(alpha: 0.15)
                              : Colors.grey.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          driver.isAvailable ? 'متاح' : 'في مشوار',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: driver.isAvailable ? AppColors.success : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    '${driver.vehicle} • ⭐ ${driver.rating}\n${driver.phone}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.4),
                  ),
                  trailing: _selectedDriverId == driver.id
                      ? const Icon(Icons.radio_button_checked, color: AppColors.primary)
                      : Icon(
                          Icons.radio_button_unchecked,
                          color: driver.isAvailable ? Colors.grey : Colors.transparent,
                        ),
                  onTap: driver.isAvailable
                      ? () => setState(() => _selectedDriverId = driver.id)
                      : null,
                ),
              ),
            );
          }),
        ],
      ),
    ),
    bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: AppButton(
            text: 'تأكيد إسناد الطلب للمندوب',
            icon: Icons.send_rounded,
            onPressed: _selectedDriverId != null
                ? () async {
                    final selectedDriver = _drivers.firstWhere(
                      (d) => d.id == _selectedDriverId,
                      orElse: () => _drivers.first,
                    );

                    if (widget.orderId != null) {
                      try {
                        await _client.from('orders').update({
                          'driver_id': selectedDriver.id,
                          'driver_name': selectedDriver.name,
                          'driver_phone': selectedDriver.phone,
                          'status': 'out_for_delivery',
                        }).eq('id', widget.orderId!);
                      } catch (e) {
                        debugPrint('Error updating order driver in Supabase: $e');
                      }
                    }

                    if (context.mounted) {
                      Navigator.pop(context, selectedDriver);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'تم إسناد الطلب للكابتن ${selectedDriver.name} بنجاح 🛵'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  }
                : null,
          ),
        ),
      ),
    );
  }
}
