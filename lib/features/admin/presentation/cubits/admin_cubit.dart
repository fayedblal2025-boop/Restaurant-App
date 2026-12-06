import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:restaurant_app/config/constants/api_constants.dart';
import 'package:restaurant_app/features/auth/domain/entities/user_entity.dart';
import 'package:restaurant_app/shared/enums/user_role.dart';
import 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  final SupabaseClient? _supabase;

  AdminCubit({SupabaseClient? supabase})
      : _supabase = supabase ?? (Supabase.instance.isInitialized ? Supabase.instance.client : null),
        super(const AdminInitial());

  // ─── Initial Data for offline/demo reliability ───
  static final List<UserEntity> _initialUsers = [
    UserEntity(
      id: 'f0000000-0000-0000-0000-000000000001',
      email: 'admin@althewaqah.sa',
      phone: '+966 50 000 0001',
      fullName: 'سلطان القحطاني',
      role: UserRole.superAdmin,
      avatarUrl: null,
      createdAt: DateTime(2025, 1, 1),
    ),
    UserEntity(
      id: 'f0000000-0000-0000-0000-000000000002',
      email: 'manager.olaya@althewaqah.sa',
      phone: '+966 50 111 2233',
      fullName: 'عبدالله السعيد',
      role: UserRole.restaurantManager,
      avatarUrl: null,
      createdAt: DateTime(2025, 2, 10),
    ),
    UserEntity(
      id: 'f0000000-0000-0000-0000-000000000003',
      email: 'ahmed.driver@althewaqah.sa',
      phone: '+966 55 987 6543',
      fullName: 'كابتن أحمد سامي',
      role: UserRole.driver,
      avatarUrl: null,
      createdAt: DateTime(2025, 3, 5),
    ),
    UserEntity(
      id: 'f0000000-0000-0000-0000-000000000004',
      email: 'chef.antonio@althewaqah.sa',
      phone: '+966 55 444 5566',
      fullName: 'الشيف أنطونيو ماركو',
      role: UserRole.kitchenStaff,
      avatarUrl: null,
      createdAt: DateTime(2025, 2, 15),
    ),
    UserEntity(
      id: 'f0000000-0000-0000-0000-000000000005',
      email: 'sara.customer@gmail.com',
      phone: '+966 55 123 4567',
      fullName: 'سارة محمد',
      role: UserRole.customer,
      avatarUrl: null,
      createdAt: DateTime(2025, 4, 1),
    ),
    UserEntity(
      id: 'f0000000-0000-0000-0000-000000000006',
      email: 'faisal.d@outlook.com',
      phone: '+966 54 321 9876',
      fullName: 'فيصل الدوسري',
      role: UserRole.customer,
      avatarUrl: null,
      createdAt: DateTime(2025, 4, 12),
    ),
  ];

  static final Map<String, dynamic> _initialSettings = {
    'restaurantName': 'مطعم ومشاوي الفخامة',
    'restaurantPhone': '+966 11 456 7890',
    'restaurantAddress': 'طريق الملك فهد، حي الملقا، الرياض',
    'isOpen': true,
    'vatEnabled': true,
    'vatPercentage': 15.0,
    'deliveryFee': 15.0,
    'minOrderForFreeDelivery': 120.0,
    'minOrderAmount': 25.0,
    'workingHours': '11:00 ص - 01:30 ص',
    'autoAcceptOrders': false,
  };

  static final Map<String, dynamic> _initialStats = {
    'todaySales': 4850.50,
    'activeOrders': 6,
    'completedOrdersToday': 38,
    'totalStaff': 8,
    'activeDrivers': 4,
    'customerSatisfaction': 4.9,
  };

  Future<void> loadAdminData() async {
    emit(const AdminLoading());

    try {
      List<UserEntity> users = List.from(_initialUsers);
      Map<String, dynamic> settings = Map<String, dynamic>.from(_initialSettings);
      Map<String, dynamic> stats = Map<String, dynamic>.from(_initialStats);

      final client = _supabase ?? (Supabase.instance.isInitialized ? Supabase.instance.client : null);

      if (client != null) {
        // 1. Fetch live system profiles
        try {
          final response = await client.from('profiles').select().order('created_at', ascending: false);
          if (response.isNotEmpty) {
            final fetchedUsers = (response as List<dynamic>).map((row) {
              return UserEntity(
                id: row['id'] as String,
                email: row['email'] as String? ?? 'user@althewaqah.sa',
                phone: row['phone'] as String?,
                fullName: row['full_name'] as String? ?? 'مستخدم',
                avatarUrl: row['avatar_url'] as String?,
                role: UserRole.fromString(row['role'] as String? ?? 'customer'),
                createdAt: row['created_at'] != null
                    ? DateTime.tryParse(row['created_at'] as String) ?? DateTime.now()
                    : DateTime.now(),
              );
            }).toList();

            if (fetchedUsers.isNotEmpty) {
              users = fetchedUsers;
            }
          }
        } catch (e) {
          debugPrint('AdminCubit fetch profiles warning: $e');
        }

        // 2. Fetch live settings from app_settings or restaurants
        try {
          final settingsRes = await client.from('app_settings').select().limit(1);
          if (settingsRes.isNotEmpty) {
            final row = settingsRes.first;
            if (row['restaurant_name'] != null) settings['restaurantName'] = row['restaurant_name'];
            if (row['restaurant_phone'] != null) settings['restaurantPhone'] = row['restaurant_phone'];
            if (row['restaurant_address'] != null) settings['restaurantAddress'] = row['restaurant_address'];
            if (row['working_hours'] != null) settings['workingHours'] = row['working_hours'];
            if (row['is_open'] != null) settings['isOpen'] = row['is_open'] == true;
            if (row['vat_enabled'] != null) settings['vatEnabled'] = row['vat_enabled'] == true;
            if (row['vat_rate'] != null) settings['vatPercentage'] = ((row['vat_rate'] as num) * 100).toDouble();
            if (row['delivery_fee'] != null) settings['deliveryFee'] = (row['delivery_fee'] as num).toDouble();
            if (row['min_order_for_free_delivery'] != null) {
              settings['minOrderForFreeDelivery'] = (row['min_order_for_free_delivery'] as num).toDouble();
            }
            if (row['min_order_amount'] != null) settings['minOrderAmount'] = (row['min_order_amount'] as num).toDouble();
          }
        } catch (e) {
          debugPrint('AdminCubit fetch settings warning: $e');
        }

        // 3. Aggregate live performance metrics from orders, reviews, and profiles
        try {
          final ordersRes = await client.from('orders').select('total, status, created_at');
          if (ordersRes.isNotEmpty) {
            double todaySales = 0.0;
            int activeOrders = 0;
            int completedOrders = 0;

            for (final o in ordersRes) {
              final st = o['status']?.toString().toLowerCase() ?? '';
              final total = (o['total'] as num?)?.toDouble() ?? 0.0;

              if (st == 'delivered' || st == 'completed') {
                completedOrders++;
                todaySales += total;
              } else if (st == 'pending' || st == 'accepted' || st == 'preparing' || st == 'ready' || st == 'on_the_way') {
                activeOrders++;
              }
            }

            if (todaySales > 0) stats['todaySales'] = todaySales;
            if (activeOrders > 0) stats['activeOrders'] = activeOrders;
            if (completedOrders > 0) stats['completedOrdersToday'] = completedOrders;
          }

          // Dynamic Staff & Driver Count
          final staffCount = users.where((u) => u.role == UserRole.kitchenStaff || u.role == UserRole.restaurantManager).length;
          final driverCount = users.where((u) => u.role == UserRole.driver).length;
          if (staffCount > 0) stats['totalStaff'] = staffCount;
          if (driverCount > 0) stats['activeDrivers'] = driverCount;

          // Customer Satisfaction Rating
          final reviewsRes = await client.from('reviews').select('food_rating, delivery_rating');
          if (reviewsRes.isNotEmpty) {
            double sumRatings = 0.0;
            int count = 0;
            for (final r in reviewsRes) {
              final fr = (r['food_rating'] as num?)?.toDouble();
              final dr = (r['delivery_rating'] as num?)?.toDouble();
              if (fr != null) {
                sumRatings += fr;
                count++;
              }
              if (dr != null) {
                sumRatings += dr;
                count++;
              }
            }
            if (count > 0) {
              stats['customerSatisfaction'] = double.parse((sumRatings / count).toStringAsFixed(1));
            }
          }
        } catch (e) {
          debugPrint('AdminCubit aggregate stats warning: $e');
        }
      }

      emit(AdminLoaded(
        users: users,
        settings: settings,
        stats: stats,
      ));
    } catch (e) {
      emit(AdminError(message: 'حدث خطأ أثناء تحميل بيانات الإدارة: $e'));
    }
  }

  void searchUsers(String query) {
    if (state is AdminLoaded) {
      final current = state as AdminLoaded;
      emit(current.copyWith(searchQuery: query));
    }
  }

  void filterByRole(UserRole? role) {
    if (state is AdminLoaded) {
      final current = state as AdminLoaded;
      if (role == null) {
        emit(current.copyWith(clearRoleFilter: true));
      } else {
        emit(current.copyWith(selectedRoleFilter: role));
      }
    }
  }

  Future<void> updateUserRole(String userId, UserRole newRole) async {
    if (state is AdminLoaded) {
      final current = state as AdminLoaded;
      final updatedList = current.users.map((u) {
        if (u.id == userId) {
          return u.copyWith(role: newRole);
        }
        return u;
      }).toList();

      emit(current.copyWith(users: updatedList));

      // Attempt remote Supabase update
      final client = _supabase ?? (Supabase.instance.isInitialized ? Supabase.instance.client : null);
      if (client != null) {
        try {
          await client
              .from('profiles')
              .update({'role': newRole.value})
              .eq('id', userId);
        } catch (e) {
          debugPrint('updateUserRole error: $e');
        }
      }
    }
  }

  Future<String?> addNewUser({
    required String fullName,
    required String email,
    required String phone,
    required UserRole role,
    String? password,
  }) async {
    final pwd = (password != null && password.trim().isNotEmpty)
        ? password.trim()
        : '123456';

    // 1. محاولة إنشاء المستخدم في Supabase Auth
    try {
      final tempClient = SupabaseClient(
        ApiConstants.supabaseUrl,
        ApiConstants.supabaseAnonKey,
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );

      final authRes = await tempClient.auth.signUp(
        email: email,
        password: pwd,
        data: {
          'full_name': fullName,
          'phone': phone,
          'role': role.value,
        },
      );

      if (authRes.user != null) {
        // تم إنشاء المستخدم بنجاح في auth.users وقام المشغل بإنشاء الملف في profiles
        await loadAdminData();
        return null;
      }
    } on AuthException catch (e) {
      _addLocalUser(fullName, email, phone, role);
      if (e.message.toLowerCase().contains('rate limit')) {
        return 'تم تجاوز حد إرسال الرسائل (Rate Limit). يُرجى تعطيل "Confirm email" من إعدادات Supabase لإنشاء الحسابات بدون قيود.';
      }
      return e.message;
    } catch (e) {
      _addLocalUser(fullName, email, phone, role);
      return 'تعذر الحفظ في قاعدة البيانات: $e';
    }

    _addLocalUser(fullName, email, phone, role);
    return null;
  }

  void _addLocalUser(String fullName, String email, String phone, UserRole role) {
    if (state is AdminLoaded) {
      final current = state as AdminLoaded;
      final newUser = UserEntity(
        id: const Uuid().v4(),
        email: email,
        phone: phone,
        fullName: fullName,
        role: role,
        avatarUrl: null,
        createdAt: DateTime.now(),
      );
      emit(current.copyWith(users: [newUser, ...current.users]));
    }
  }

  Future<void> deleteUser(String userId) async {
    if (state is AdminLoaded) {
      final current = state as AdminLoaded;
      final updatedList = current.users.where((u) => u.id != userId).toList();
      emit(current.copyWith(users: updatedList));

      final client = _supabase ?? (Supabase.instance.isInitialized ? Supabase.instance.client : null);
      if (client != null) {
        try {
          await client.from('profiles').delete().eq('id', userId);
        } catch (e) {
          debugPrint('deleteUser error: $e');
        }
      }
    }
  }

  Future<void> updateSettings(Map<String, dynamic> newSettings) async {
    if (state is AdminLoaded) {
      final current = state as AdminLoaded;
      final merged = Map<String, dynamic>.from(current.settings)..addAll(newSettings);
      emit(current.copyWith(settings: merged));

      final client = _supabase ?? (Supabase.instance.isInitialized ? Supabase.instance.client : null);
      if (client != null) {
        try {
          final payload = <String, dynamic>{};
          if (newSettings.containsKey('restaurantName')) payload['restaurant_name'] = newSettings['restaurantName'];
          if (newSettings.containsKey('restaurantPhone')) payload['restaurant_phone'] = newSettings['restaurantPhone'];
          if (newSettings.containsKey('restaurantAddress')) payload['restaurant_address'] = newSettings['restaurantAddress'];
          if (newSettings.containsKey('workingHours')) payload['working_hours'] = newSettings['workingHours'];
          if (newSettings.containsKey('isOpen')) payload['is_open'] = newSettings['isOpen'];
          if (newSettings.containsKey('vatEnabled')) payload['vat_enabled'] = newSettings['vatEnabled'];
          if (newSettings.containsKey('vatPercentage')) payload['vat_rate'] = (newSettings['vatPercentage'] as num) / 100.0;
          if (newSettings.containsKey('deliveryFee')) payload['delivery_fee'] = newSettings['deliveryFee'];
          if (newSettings.containsKey('minOrderForFreeDelivery')) {
            payload['min_order_for_free_delivery'] = newSettings['minOrderForFreeDelivery'];
          }
          if (newSettings.containsKey('minOrderAmount')) payload['min_order_amount'] = newSettings['minOrderAmount'];

          if (payload.isNotEmpty) {
            payload['updated_at'] = DateTime.now().toIso8601String();
            await client.from('app_settings').upsert(payload);

            // Also synchronize isOpen with primary restaurant branch if updated
            if (newSettings.containsKey('isOpen')) {
              await client.from('restaurants').update({'is_open': newSettings['isOpen']}).neq('id', '00000000-0000-0000-0000-000000000000');
            }
          }
        } catch (e) {
          debugPrint('AdminCubit updateSettings error: $e');
        }
      }
    }
  }
}
