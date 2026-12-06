import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/shared/enums/user_role.dart';

class SystemUserRecord {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  UserRole role;
  bool isActive;
  final DateTime createdAt;

  SystemUserRecord({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.isActive = true,
    required this.createdAt,
  });

  factory SystemUserRecord.fromSupabase(Map<String, dynamic> map) {
    return SystemUserRecord(
      id: map['id']?.toString() ?? '',
      fullName: map['full_name']?.toString() ?? 'مستخدم',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      role: UserRole.fromString(map['role']?.toString() ?? 'customer'),
      isActive: map['is_active'] != false,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

/// شاشة إدارة المستخدمين الشاملة في النظام (System Users CRUD) للمشرف العام
class AdminSystemUsersScreen extends StatefulWidget {
  const AdminSystemUsersScreen({super.key});

  @override
  State<AdminSystemUsersScreen> createState() => _AdminSystemUsersScreenState();
}

class _AdminSystemUsersScreenState extends State<AdminSystemUsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  UserRole? _filterRole;
  bool _isLoading = false;

  final List<SystemUserRecord> _users = [
    SystemUserRecord(
      id: 'f0000000-0000-0000-0000-000000000001',
      fullName: 'سلطان القحطاني',
      email: 'admin@althewaqah.sa',
      phone: '+966 50 000 0001',
      role: UserRole.superAdmin,
      isActive: true,
      createdAt: DateTime(2025, 1, 1),
    ),
    SystemUserRecord(
      id: 'f0000000-0000-0000-0000-000000000002',
      fullName: 'عبدالله السعيد',
      email: 'manager.olaya@althewaqah.sa',
      phone: '+966 50 111 2233',
      role: UserRole.restaurantManager,
      isActive: true,
      createdAt: DateTime(2025, 2, 10),
    ),
    SystemUserRecord(
      id: 'f0000000-0000-0000-0000-000000000003',
      fullName: 'كابتن أحمد سامي',
      email: 'ahmed.driver@althewaqah.sa',
      phone: '+966 55 987 6543',
      role: UserRole.driver,
      isActive: true,
      createdAt: DateTime(2025, 3, 5),
    ),
    SystemUserRecord(
      id: 'f0000000-0000-0000-0000-000000000004',
      fullName: 'الشيف أنطونيو ماركو',
      email: 'chef.antonio@althewaqah.sa',
      phone: '+966 55 444 5566',
      role: UserRole.kitchenStaff,
      isActive: true,
      createdAt: DateTime(2025, 2, 15),
    ),
    SystemUserRecord(
      id: 'f0000000-0000-0000-0000-000000000005',
      fullName: 'سارة محمد',
      email: 'sara.customer@gmail.com',
      phone: '+966 55 123 4567',
      role: UserRole.customer,
      isActive: true,
      createdAt: DateTime(2025, 4, 1),
    ),
    SystemUserRecord(
      id: 'f0000000-0000-0000-0000-000000000006',
      fullName: 'فيصل الدوسري',
      email: 'faisal.d@outlook.com',
      phone: '+966 54 321 9876',
      role: UserRole.customer,
      isActive: false,
      createdAt: DateTime(2025, 4, 12),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    if (!Supabase.instance.isInitialized) return;

    setState(() => _isLoading = true);
    try {
      final res = await Supabase.instance.client
          .from('profiles')
          .select()
          .order('created_at', ascending: false);

      if (res.isNotEmpty) {
        final list = (res as List<dynamic>)
            .map((e) => SystemUserRecord.fromSupabase(e as Map<String, dynamic>))
            .toList();

        if (mounted) {
          setState(() {
            _users.clear();
            _users.addAll(list);
          });
        }
      }
    } catch (e) {
      debugPrint('AdminSystemUsersScreen fetch profiles error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SystemUserRecord> get _filteredUsers {
    final query = _searchController.text.trim().toLowerCase();
    return _users.where((u) {
      final matchesQuery = query.isEmpty ||
          u.fullName.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          u.phone.contains(query);

      final matchesRole = _filterRole == null || u.role == _filterRole;

      return matchesQuery && matchesRole;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('إدارة مستخدمي النظام'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded),
            tooltip: 'إضافة مستخدم جديد',
            onPressed: () => _showUserDialog(context, null),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUserDialog(context, null),
        icon: const Icon(Icons.add_rounded),
        label: const Text('مستخدم جديد'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'بحث بالاسم، البريد أو الجوال...',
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
                      _buildRoleFilterChip('الكل', null, isDark),
                      const SizedBox(width: 8),
                      _buildRoleFilterChip(
                          'عملاء', UserRole.customer, isDark),
                      const SizedBox(width: 8),
                      _buildRoleFilterChip(
                          'مدراء مطاعم', UserRole.restaurantManager, isDark),
                      const SizedBox(width: 8),
                      _buildRoleFilterChip(
                          'طاقم مطبخ', UserRole.kitchenStaff, isDark),
                      const SizedBox(width: 8),
                      _buildRoleFilterChip('مناديب', UserRole.driver, isDark),
                      const SizedBox(width: 8),
                      _buildRoleFilterChip(
                          'مشرفين', UserRole.superAdmin, isDark),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (_isLoading)
            const LinearProgressIndicator(color: AppColors.primary),

          // Users List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadUsers,
              child: _filteredUsers.isEmpty
                  ? SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Container(
                        height: 300,
                        alignment: Alignment.center,
                        child: Text(
                          'لا توجد نتائج مطابقة',
                          style: TextStyle(
                            color: isDark ? Colors.white60 : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                      itemCount: _filteredUsers.length,
                      separatorBuilder: (ctx, i) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        return FadeInUp(
                          duration: Duration(milliseconds: 150 + (index * 30)),
                          child: _buildUserCard(user, isDark),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleFilterChip(String label, UserRole? role, bool isDark) {
    final isSelected = _filterRole == role;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _filterRole = role),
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

  Widget _buildUserCard(SystemUserRecord user, bool isDark) {
    Color roleColor;
    String roleLabel;
    IconData roleIcon;

    switch (user.role) {
      case UserRole.superAdmin:
        roleColor = Colors.red;
        roleLabel = 'مشرف نظام';
        roleIcon = Icons.shield_rounded;
        break;
      case UserRole.restaurantManager:
        roleColor = AppColors.primary;
        roleLabel = 'مدير مطعم';
        roleIcon = Icons.admin_panel_settings_rounded;
        break;
      case UserRole.kitchenStaff:
        roleColor = AppColors.secondary;
        roleLabel = 'طاقم مطبخ';
        roleIcon = Icons.restaurant_rounded;
        break;
      case UserRole.driver:
        roleColor = Colors.purple;
        roleLabel = 'مندوب توصيل';
        roleIcon = Icons.delivery_dining_rounded;
        break;
      case UserRole.customer:
        roleColor = Colors.teal;
        roleLabel = 'عميل';
        roleIcon = Icons.person_rounded;
        break;
    }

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
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: roleColor.withValues(alpha: 0.15),
                child: Icon(roleIcon, color: roleColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.fullName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: roleColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            roleLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: roleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${user.email} • ${user.phone}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white60 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: user.isActive,
                activeThumbColor: AppColors.success,
                onChanged: (val) {
                  setState(() => user.isActive = val);
                },
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Text(
                user.isActive ? 'الحساب مفعل' : 'الحساب موقوف',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: user.isActive ? AppColors.success : AppColors.error,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                tooltip: 'تعديل المستخدم والدور',
                onPressed: () => _showUserDialog(context, user),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 20, color: AppColors.error),
                tooltip: 'حذف المستخدم',
                onPressed: () => _confirmDeleteUser(context, user),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showUserDialog(BuildContext context, SystemUserRecord? existingUser) {
    final isEditing = existingUser != null;
    final nameCtrl = TextEditingController(text: existingUser?.fullName ?? '');
    final emailCtrl = TextEditingController(text: existingUser?.email ?? '');
    final phoneCtrl = TextEditingController(text: existingUser?.phone ?? '');
    UserRole selectedRole = existingUser?.role ?? UserRole.customer;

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
                  Text(
                    isEditing ? 'تعديل بيانات المستخدم' : 'إضافة مستخدم جديد للنظام',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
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
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      prefixIcon: Icon(Icons.email_rounded),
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
                  DropdownButtonFormField<UserRole>(
                    initialValue: selectedRole,
                    decoration: const InputDecoration(
                      labelText: 'الدور في النظام',
                      prefixIcon: Icon(Icons.security_rounded),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: UserRole.customer, child: Text('عميل (Customer)')),
                      DropdownMenuItem(
                          value: UserRole.restaurantManager,
                          child: Text('مدير مطعم (Manager)')),
                      DropdownMenuItem(
                          value: UserRole.kitchenStaff,
                          child: Text('طاقم مطبخ (Kitchen)')),
                      DropdownMenuItem(
                          value: UserRole.driver,
                          child: Text('مندوب توصيل (Driver)')),
                      DropdownMenuItem(
                          value: UserRole.superAdmin,
                          child: Text('مشرف عام (Super Admin)')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedRole = val);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    text: isEditing ? 'حفظ التعديلات' : 'إنشاء المستخدم',
                    icon: Icons.check_circle_rounded,
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty ||
                          phoneCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('يرجى كتابة الاسم ورقم الجوال'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }

                      final fullName = nameCtrl.text.trim();
                      final email = emailCtrl.text.trim().isEmpty
                          ? 'user_${DateTime.now().millisecondsSinceEpoch}@althewaqah.sa'
                          : emailCtrl.text.trim();
                      final phone = phoneCtrl.text.trim();

                      if (isEditing) {
                        final idx = _users
                            .indexWhere((u) => u.id == existingUser.id);
                        if (idx != -1) {
                          setState(() {
                            _users[idx] = SystemUserRecord(
                              id: existingUser.id,
                              fullName: fullName,
                              email: email,
                              phone: phone,
                              role: selectedRole,
                              isActive: existingUser.isActive,
                              createdAt: existingUser.createdAt,
                            );
                          });
                        }

                        if (Supabase.instance.isInitialized) {
                          try {
                            await Supabase.instance.client
                                .from('profiles')
                                .update({
                              'full_name': fullName,
                              'email': email,
                              'phone': phone,
                              'role': selectedRole.value,
                              'updated_at': DateTime.now().toIso8601String(),
                            }).eq('id', existingUser.id);
                          } catch (e) {
                            debugPrint('Supabase update user error: $e');
                          }
                        }
                      } else {
                        final newId = const Uuid().v4();
                        final newUser = SystemUserRecord(
                          id: newId,
                          fullName: fullName,
                          email: email,
                          phone: phone,
                          role: selectedRole,
                          isActive: true,
                          createdAt: DateTime.now(),
                        );

                        setState(() {
                          _users.insert(0, newUser);
                        });

                        if (Supabase.instance.isInitialized) {
                          try {
                            await Supabase.instance.client
                                .from('profiles')
                                .insert({
                              'id': newId,
                              'full_name': fullName,
                              'email': email,
                              'phone': phone,
                              'role': selectedRole.value,
                              'created_at': DateTime.now().toIso8601String(),
                            });
                          } catch (e) {
                            debugPrint('Supabase insert user error: $e');
                          }
                        }
                      }

                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isEditing
                                ? 'تم تحديث بيانات المستخدم في النظام ✅'
                                : 'تم إنشاء المستخدم وحفظه في النظام بنجاح ✅'),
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
      ),
    );
  }

  void _confirmDeleteUser(BuildContext context, SystemUserRecord user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المستخدم'),
        content: Text('هل أنت متأكد من رغبتك في حذف حساب ${user.fullName} نهائياً؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              final userId = user.id;
              setState(() {
                _users.removeWhere((u) => u.id == userId);
              });

              if (Supabase.instance.isInitialized) {
                try {
                  await Supabase.instance.client
                      .from('profiles')
                      .delete()
                      .eq('id', userId);
                } catch (e) {
                  debugPrint('Supabase delete user error: $e');
                }
              }

              if (ctx.mounted) {
                Navigator.pop(ctx);
              }
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم حذف المستخدم من النظام بنجاح'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            child: const Text('حذف', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
