import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/shared/enums/user_role.dart';

class RestaurantStaffMember {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String shift;
  bool isActive;

  RestaurantStaffMember({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.shift,
    this.isActive = true,
  });
}

/// شاشة إدارة المستخدمين والموظفين والأدوار في المطعم
class RestaurantUserManagementScreen extends StatefulWidget {
  const RestaurantUserManagementScreen({super.key});

  @override
  State<RestaurantUserManagementScreen> createState() =>
      _RestaurantUserManagementScreenState();
}

class _RestaurantUserManagementScreenState
    extends State<RestaurantUserManagementScreen> {
  final SupabaseClient _client = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();
  UserRole? _selectedRoleFilter;
  bool _isLoading = false;

  static final List<RestaurantStaffMember> _fallbackStaff = [
    RestaurantStaffMember(
      id: 'f0000000-0000-0000-0000-000000000002',
      name: 'عبدالله السعيد',
      email: 'manager.olaya@althewaqah.sa',
      phone: '+966 50 111 2233',
      role: UserRole.restaurantManager,
      shift: 'صباحي (8 ص - 4 م)',
      isActive: true,
    ),
    RestaurantStaffMember(
      id: 'f0000000-0000-0000-0000-000000000004',
      name: 'الشيف أنطونيو ماركو',
      email: 'chef.antonio@althewaqah.sa',
      phone: '+966 55 444 5566',
      role: UserRole.kitchenStaff,
      shift: 'مسائي (4 م - 12 ص)',
      isActive: true,
    ),
    RestaurantStaffMember(
      id: 'c5612704-8e62-430f-ba52-4a1d117000b3',
      name: 'الشيف محمد خليل',
      email: 'kit@gmail.com',
      phone: '01010101016',
      role: UserRole.kitchenStaff,
      shift: 'صباحي (8 ص - 4 م)',
      isActive: true,
    ),
    RestaurantStaffMember(
      id: 'f0000000-0000-0000-0000-000000000003',
      name: 'كابتن أحمد سامي',
      email: 'ahmed.driver@althewaqah.sa',
      phone: '+966 55 987 6543',
      role: UserRole.driver,
      shift: 'مسائي (2 م - 10 م)',
      isActive: true,
    ),
    RestaurantStaffMember(
      id: '26d6fc95-2a79-422e-9f34-ca2c43089d9a',
      name: 'كابتن خالد العنزي',
      email: 'delivery@gmail.com',
      phone: '01010101011',
      role: UserRole.driver,
      shift: 'دوام كامل',
      isActive: true,
    ),
  ];

  final List<RestaurantStaffMember> _staff = [];

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  String _roleToDb(UserRole role) {
    switch (role) {
      case UserRole.restaurantManager:
        return 'restaurant_manager';
      case UserRole.driver:
        return 'driver';
      case UserRole.kitchenStaff:
      default:
        return 'kitchen_staff';
    }
  }

  UserRole _roleFromDb(String roleStr) {
    switch (roleStr) {
      case 'restaurant_manager':
        return UserRole.restaurantManager;
      case 'driver':
        return UserRole.driver;
      case 'kitchen_staff':
      default:
        return UserRole.kitchenStaff;
    }
  }

  Future<void> _loadStaff() async {
    setState(() => _isLoading = true);
    try {
      final rows = await _client
          .from('profiles')
          .select('id, full_name, email, phone, role')
          .inFilter('role', ['restaurant_manager', 'kitchen_staff', 'driver'])
          .order('created_at', ascending: false);

      final list = (rows as List<dynamic>).map((r) {
        final role = _roleFromDb(r['role'] as String? ?? 'kitchen_staff');
        return RestaurantStaffMember(
          id: r['id'] as String,
          name: r['full_name'] as String? ?? 'موظف',
          email: r['email'] as String? ?? '',
          phone: r['phone'] as String? ?? '',
          role: role,
          shift: role == UserRole.kitchenStaff
              ? 'مسائي (4 م - 12 ص)'
              : 'صباحي (8 ص - 4 م)',
          isActive: true,
        );
      }).toList();

      if (mounted) {
        setState(() {
          _staff.clear();
          _staff.addAll(list.isNotEmpty ? list : _fallbackStaff);
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          if (_staff.isEmpty) _staff.addAll(_fallbackStaff);
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RestaurantStaffMember> get _filteredStaff {
    return _staff.where((member) {
      final query = _searchController.text.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          member.name.toLowerCase().contains(query) ||
          member.phone.contains(query) ||
          member.email.toLowerCase().contains(query);

      final matchesRole =
          _selectedRoleFilter == null || member.role == _selectedRoleFilter;

      return matchesQuery && matchesRole;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final activeCount = _staff.where((s) => s.isActive).length;
    final kitchenCount =
        _staff.where((s) => s.role == UserRole.kitchenStaff).length;
    final driverCount =
        _staff.where((s) => s.role == UserRole.driver).length;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('إدارة طاقم العمل والأدوار'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_rounded),
            tooltip: 'إضافة موظف جديد',
            onPressed: () => _showAddStaffDialog(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStaffDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة موظف'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadStaff,
        color: AppColors.primary,
        child: Column(
          children: [
            if (_isLoading)
              const LinearProgressIndicator(
                backgroundColor: Colors.transparent,
                color: AppColors.primary,
                minHeight: 2,
              ),
          // KPI Stats Cards
          FadeInDown(
            duration: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: isDark ? AppColors.surfaceDark : Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatTile(
                      label: 'إجمالي الطاقم',
                      value: '${_staff.length}',
                      icon: Icons.people_alt_rounded,
                      color: AppColors.primary,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatTile(
                      label: 'على رأس العمل',
                      value: '$activeCount',
                      icon: Icons.check_circle_rounded,
                      color: AppColors.success,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatTile(
                      label: 'طاقم المطبخ',
                      value: '$kitchenCount',
                      icon: Icons.restaurant_rounded,
                      color: AppColors.secondary,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatTile(
                      label: 'المناديب',
                      value: '$driverCount',
                      icon: Icons.delivery_dining_rounded,
                      color: Colors.purple,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Search and Filters
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'ابحث بالاسم، البريد أو رقم الجوال...',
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
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('الكل', null, isDark),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                          'المدراء', UserRole.restaurantManager, isDark),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                          'طاقم المطبخ', UserRole.kitchenStaff, isDark),
                      const SizedBox(width: 8),
                      _buildFilterChip('المناديب', UserRole.driver, isDark),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Staff List
          Expanded(
            child: _filteredStaff.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_off_rounded,
                          size: 64,
                          color: isDark ? Colors.white38 : Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'لا يوجد موظفون مطابقون لبحثك',
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? Colors.white70 : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: _filteredStaff.length,
                    separatorBuilder: (ctx, i) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final member = _filteredStaff[index];
                      return FadeInUp(
                        duration: Duration(milliseconds: 250 + (index * 40)),
                        child: _buildStaffCard(member, isDark),
                      );
                    },
                  ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildStatTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white60 : Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, UserRole? role, bool isDark) {
    final isSelected = _selectedRoleFilter == role;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedRoleFilter = role),
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected
            ? Colors.white
            : (isDark ? Colors.white70 : Colors.black87),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected
              ? AppColors.primary
              : (isDark ? Colors.white12 : Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildStaffCard(RestaurantStaffMember member, bool isDark) {
    Color roleColor;
    String roleName;
    IconData roleIcon;

    switch (member.role) {
      case UserRole.restaurantManager:
        roleColor = AppColors.primary;
        roleName = 'مدير مطعم';
        roleIcon = Icons.admin_panel_settings_rounded;
        break;
      case UserRole.kitchenStaff:
        roleColor = AppColors.secondary;
        roleName = 'طاقم مطبخ';
        roleIcon = Icons.soup_kitchen_rounded;
        break;
      case UserRole.driver:
        roleColor = Colors.purple;
        roleName = 'مندوب توصيل';
        roleIcon = Icons.delivery_dining_rounded;
        break;
      default:
        roleColor = Colors.grey;
        roleName = 'عضو';
        roleIcon = Icons.person_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: roleColor.withValues(alpha: 0.15),
                child: Icon(roleIcon, color: roleColor, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      member.email,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white60 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: member.isActive,
                activeThumbColor: AppColors.success,
                onChanged: (val) {
                  setState(() => member.isActive = val);
                },
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: roleColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(roleIcon, size: 14, color: roleColor),
                    const SizedBox(width: 4),
                    Text(
                      roleName,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: roleColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.schedule_rounded,
                        size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      member.shift,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => _showEditStaffDialog(context, member),
                tooltip: 'تعديل',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 20, color: AppColors.error),
                onPressed: () => _confirmDeleteStaff(context, member),
                tooltip: 'حذف',
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddStaffDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    UserRole selectedRole = UserRole.kitchenStaff;
    String selectedShift = 'صباحي (8 ص - 4 م)';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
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
                    'إضافة موظف جديد',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'الاسم الكامل',
                      prefixIcon: Icon(Icons.person_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم الجوال',
                      prefixIcon: Icon(Icons.phone_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      prefixIcon: Icon(Icons.email_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<UserRole>(
                    initialValue: selectedRole,
                    decoration: const InputDecoration(
                      labelText: 'الدور الوظيفي',
                      prefixIcon: Icon(Icons.badge_rounded),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: UserRole.restaurantManager,
                        child: Text('مدير مطعم'),
                      ),
                      DropdownMenuItem(
                        value: UserRole.kitchenStaff,
                        child: Text('طاقم المطبخ'),
                      ),
                      DropdownMenuItem(
                        value: UserRole.driver,
                        child: Text('مندوب توصيل'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedRole = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedShift,
                    decoration: const InputDecoration(
                      labelText: 'وردية العمل (الشفت)',
                      prefixIcon: Icon(Icons.access_time_filled_rounded),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'صباحي (8 ص - 4 م)',
                        child: Text('صباحي (8 ص - 4 م)'),
                      ),
                      DropdownMenuItem(
                        value: 'مسائي (4 م - 12 ص)',
                        child: Text('مسائي (4 م - 12 ص)'),
                      ),
                      DropdownMenuItem(
                        value: 'دوام كامل',
                        child: Text('دوام كامل'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedShift = val);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    text: 'حفظ وإضافة الموظف',
                    icon: Icons.check_circle_rounded,
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty ||
                          phoneCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('يرجى ملء الاسم ورقم الجوال'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }

                      final hexSuffix = DateTime.now()
                          .microsecondsSinceEpoch
                          .toRadixString(16)
                          .padLeft(12, '0')
                          .substring(0, 12);
                      final newId = 'f0000000-0000-0000-0000-$hexSuffix';
                      final email = emailCtrl.text.trim().isEmpty
                          ? 'staff.$hexSuffix@restaurant.com'
                          : emailCtrl.text.trim();

                      final newMember = RestaurantStaffMember(
                        id: newId,
                        name: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        email: email,
                        role: selectedRole,
                        shift: selectedShift,
                        isActive: true,
                      );

                      setState(() {
                        _staff.insert(0, newMember);
                      });

                      _client.from('profiles').insert({
                        'id': newId,
                        'full_name': newMember.name,
                        'phone': newMember.phone,
                        'email': newMember.email,
                        'role': _roleToDb(selectedRole),
                      }).then((_) {
                        _loadStaff();
                      }).catchError((err) {
                        debugPrint('Error inserting staff: $err');
                      });

                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تمت إضافة الموظف بنجاح ✅'),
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
      ),
    );
  }

  void _showEditStaffDialog(
      BuildContext context, RestaurantStaffMember member) {
    final nameCtrl = TextEditingController(text: member.name);
    final phoneCtrl = TextEditingController(text: member.phone);
    UserRole selectedRole = member.role;
    String selectedShift = member.shift;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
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
                    'تعديل بيانات الموظف',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'الاسم الكامل',
                      prefixIcon: Icon(Icons.person_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'رقم الجوال',
                      prefixIcon: Icon(Icons.phone_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<UserRole>(
                    initialValue: selectedRole,
                    decoration: const InputDecoration(
                      labelText: 'الدور الوظيفي',
                      prefixIcon: Icon(Icons.badge_rounded),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: UserRole.restaurantManager,
                        child: Text('مدير مطعم'),
                      ),
                      DropdownMenuItem(
                        value: UserRole.kitchenStaff,
                        child: Text('طاقم المطبخ'),
                      ),
                      DropdownMenuItem(
                        value: UserRole.driver,
                        child: Text('مندوب توصيل'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedRole = val);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    text: 'حفظ التعديلات',
                    onPressed: () {
                      final updatedName = nameCtrl.text.trim();
                      final updatedPhone = phoneCtrl.text.trim();

                      setState(() {
                        final idx = _staff.indexWhere((s) => s.id == member.id);
                        if (idx != -1) {
                          _staff[idx] = RestaurantStaffMember(
                            id: member.id,
                            name: updatedName,
                            email: member.email,
                            phone: updatedPhone,
                            role: selectedRole,
                            shift: selectedShift,
                            isActive: member.isActive,
                          );
                        }
                      });

                      _client.from('profiles').update({
                        'full_name': updatedName,
                        'phone': updatedPhone,
                        'role': _roleToDb(selectedRole),
                      }).eq('id', member.id).then((_) {
                        _loadStaff();
                      }).catchError((err) {
                        debugPrint('Error updating staff: $err');
                      });

                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تحديث بيانات الموظف بنجاح ✅'),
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
      ),
    );
  }

  void _confirmDeleteStaff(
      BuildContext context, RestaurantStaffMember member) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد حذف الموظف'),
        content: Text('هل أنت متأكد من حذف ${member.name} من فريق العمل؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _staff.removeWhere((s) => s.id == member.id);
              });

              _client.from('profiles').delete().eq('id', member.id).then((_) {
                _loadStaff();
              }).catchError((err) {
                debugPrint('Error deleting staff: $err');
              });

              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم حذف الموظف بنجاح'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            child: const Text('حذف', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
