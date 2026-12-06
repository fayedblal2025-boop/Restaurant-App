import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';

class RestaurantBranchItem {
  final String id;
  final String name;
  final String city;
  final String address;
  final String phone;
  final double rating;
  final double commissionRate;
  final double deliveryRadiusKm;
  bool isOpen;

  RestaurantBranchItem({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.phone,
    required this.rating,
    required this.commissionRate,
    required this.deliveryRadiusKm,
    this.isOpen = true,
  });

  factory RestaurantBranchItem.fromSupabase(Map<String, dynamic> map) {
    return RestaurantBranchItem(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? 'فرع بدون اسم',
      city: map['city']?.toString() ?? 'الرياض',
      address: map['address']?.toString() ?? 'وسط المدينة',
      phone: map['phone']?.toString() ?? '+966 11 000 0000',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.9,
      commissionRate: (map['commission_rate'] as num?)?.toDouble() ?? 12.0,
      deliveryRadiusKm: (map['delivery_radius_km'] as num?)?.toDouble() ?? 15.0,
      isOpen: map['is_open'] != false,
    );
  }
}

/// شاشة إدارة المطاعم والفروع (Single & Multi-Branch Management) للمشرف العام
class AdminRestaurantManagementScreen extends StatefulWidget {
  const AdminRestaurantManagementScreen({super.key});

  @override
  State<AdminRestaurantManagementScreen> createState() =>
      _AdminRestaurantManagementScreenState();
}

class _AdminRestaurantManagementScreenState
    extends State<AdminRestaurantManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isMultiBranchEnabled = true;
  bool _isLoading = false;

  final List<RestaurantBranchItem> _branches = [
    RestaurantBranchItem(
      id: 'a0000000-0000-0000-0000-000000000001',
      name: 'مطعم الذواقة - فرع العليا الرئيسي',
      city: 'الرياض',
      address: 'شارع التحلية، حي العليا',
      phone: '+966 11 456 7890',
      rating: 4.9,
      commissionRate: 12.0,
      deliveryRadiusKm: 15.0,
      isOpen: true,
    ),
    RestaurantBranchItem(
      id: 'a0000000-0000-0000-0000-000000000002',
      name: 'مطعم الذواقة - فرع النخيل مول',
      city: 'الرياض',
      address: 'طريق الإمام سعود، مخرج 9',
      phone: '+966 11 234 5678',
      rating: 4.7,
      commissionRate: 12.0,
      deliveryRadiusKm: 12.0,
      isOpen: true,
    ),
    RestaurantBranchItem(
      id: 'a0000000-0000-0000-0000-000000000003',
      name: 'مطعم الذواقة - فرع كورنيش جدة',
      city: 'جدة',
      address: 'طريق الكورنيش، حي الشاطئ',
      phone: '+966 12 987 6543',
      rating: 4.8,
      commissionRate: 15.0,
      deliveryRadiusKm: 18.0,
      isOpen: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadBranches();
  }

  Future<void> _loadBranches() async {
    if (!Supabase.instance.isInitialized) return;

    setState(() => _isLoading = true);
    try {
      final res = await Supabase.instance.client
          .from('restaurants')
          .select()
          .order('created_at', ascending: true);

      if (res.isNotEmpty) {
        final list = (res as List<dynamic>)
            .map((e) => RestaurantBranchItem.fromSupabase(e as Map<String, dynamic>))
            .toList();

        if (mounted) {
          setState(() {
            _branches.clear();
            _branches.addAll(list);
          });
        }
      }
    } catch (e) {
      debugPrint('AdminRestaurantManagementScreen fetch error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _toggleBranchStatus(RestaurantBranchItem branch, bool val) async {
    setState(() => branch.isOpen = val);

    if (Supabase.instance.isInitialized) {
      try {
        await Supabase.instance.client
            .from('restaurants')
            .update({'is_open': val})
            .eq('id', branch.id);
      } catch (e) {
        debugPrint('Error toggling branch status in Supabase: $e');
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RestaurantBranchItem> get _filteredBranches {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _branches;
    return _branches
        .where((b) =>
            b.name.toLowerCase().contains(query) ||
            b.city.toLowerCase().contains(query) ||
            b.address.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('إدارة المطاعم والفروع'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business_rounded),
            tooltip: 'إضافة فرع جديد',
            onPressed: () => _showAddBranchSheet(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddBranchSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة فرع جديد'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadBranches,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isLoading)
                const LinearProgressIndicator(color: AppColors.primary),
              if (_isLoading) const SizedBox(height: 12),
              // ─── Multi-Branch System Mode Switch ───
              FadeInDown(
                duration: const Duration(milliseconds: 300),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? Colors.white10 : Colors.grey.shade200,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                        child: const Icon(Icons.hub_rounded,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'نظام الفروع المتعددة (Multi-Branch)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _isMultiBranchEnabled
                                  ? 'مفعل: يمكن للعملاء اختيار الفرع الأقرب جغرافياً'
                                  : 'معطل: المطعم يعمل كفرع مركزي واحد',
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
                      Switch(
                        value: _isMultiBranchEnabled,
                        activeThumbColor: AppColors.primary,
                        onChanged: (val) {
                          setState(() => _isMultiBranchEnabled = val);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Search Bar
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'ابحث باسم الفرع أو المدينة...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceDark : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Branches List
              ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: _filteredBranches.length,
                separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final branch = _filteredBranches[index];
                  return FadeInUp(
                    duration: Duration(milliseconds: 200 + (index * 40)),
                    child: _buildBranchCard(branch, isDark),
                  );
                },
              ),
              const SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBranchCard(RestaurantBranchItem branch, bool isDark) {
    return Container(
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: const Icon(Icons.storefront_rounded,
                    color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      branch.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          '${branch.city} • ${branch.address}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Colors.white60
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Switch(
                value: branch.isOpen,
                activeThumbColor: AppColors.success,
                onChanged: (val) => _toggleBranchStatus(branch, val),
              ),
            ],
          ),
          const Divider(height: 24),

          // Operational Details Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBranchMetric(
                label: 'التقييم',
                value: '${branch.rating} ★',
                color: Colors.amber.shade800,
              ),
              _buildBranchMetric(
                label: 'نطاق التوصيل',
                value: '${branch.deliveryRadiusKm} كم',
                color: AppColors.secondary,
              ),
              _buildBranchMetric(
                label: 'عمولة التطبيق',
                value: '${branch.commissionRate}%',
                color: AppColors.primary,
              ),
              _buildBranchMetric(
                label: 'حالة الفرع',
                value: branch.isOpen ? 'مستقبل للطلبات' : 'مغلق مؤقتاً',
                color: branch.isOpen ? AppColors.success : AppColors.error,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBranchMetric({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  void _showAddBranchSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final cityCtrl = TextEditingController(text: 'الرياض');
    final addressCtrl = TextEditingController();
    final radiusCtrl = TextEditingController(text: '15');
    final commissionCtrl = TextEditingController(text: '12');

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
                  'إضافة فرع مطعم جديد',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم الفرع',
                    hintText: 'مثال: مطعم الذواقة - فرع الياسمين',
                    prefixIcon: Icon(Icons.storefront_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: cityCtrl,
                        decoration: const InputDecoration(
                          labelText: 'المدينة',
                          prefixIcon: Icon(Icons.location_city_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: radiusCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'نصف قطر التوصيل (كم)',
                          prefixIcon: Icon(Icons.radar_rounded),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressCtrl,
                  decoration: const InputDecoration(
                    labelText: 'العنوان التفصيلي / الشارع',
                    prefixIcon: Icon(Icons.pin_drop_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: commissionCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'نسبة عمولة المنصة (%)',
                    prefixIcon: Icon(Icons.percent_rounded),
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'حفظ وتفعيل الفرع',
                  icon: Icons.check_circle_rounded,
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('يرجى إدخال اسم الفرع'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      return;
                    }

                    final newBranch = RestaurantBranchItem(
                      id: const Uuid().v4(),
                      name: nameCtrl.text.trim(),
                      city: cityCtrl.text.trim().isEmpty ? 'الرياض' : cityCtrl.text.trim(),
                      address: addressCtrl.text.trim().isEmpty
                          ? 'وسط المدينة'
                          : addressCtrl.text.trim(),
                      phone: '+966 11 000 0000',
                      rating: 5.0,
                      commissionRate:
                          double.tryParse(commissionCtrl.text) ?? 12.0,
                      deliveryRadiusKm:
                          double.tryParse(radiusCtrl.text) ?? 15.0,
                      isOpen: true,
                    );

                    setState(() {
                      _branches.add(newBranch);
                    });

                    if (Supabase.instance.isInitialized) {
                      try {
                        await Supabase.instance.client.from('restaurants').insert({
                          'id': newBranch.id,
                          'name': newBranch.name,
                          'city': newBranch.city,
                          'address': newBranch.address,
                          'phone': newBranch.phone,
                          'rating': newBranch.rating,
                          'commission_rate': newBranch.commissionRate,
                          'delivery_radius_km': newBranch.deliveryRadiusKm,
                          'is_open': newBranch.isOpen,
                          'vat_rate': 0.15,
                          'delivery_fee': 15.00,
                          'min_order_amount': 25.00,
                        });
                      } catch (e) {
                        debugPrint('Supabase insert branch error: $e');
                      }
                    }

                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تمت إضافة فرع المطعم وحفظه بنجاح ✅'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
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
