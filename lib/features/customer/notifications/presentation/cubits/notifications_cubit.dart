import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/notification_entity.dart';

abstract class NotificationsState extends Equatable {
  const NotificationsState();

  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

class NotificationsLoaded extends NotificationsState {
  final List<AppNotificationEntity> notifications;

  const NotificationsLoaded({required this.notifications});

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  @override
  List<Object?> get props => [notifications];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  final SupabaseClient _client;

  NotificationsCubit({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client,
        super(const NotificationsInitial()) {
    loadNotifications();
  }

  String? get _userId => _client.auth.currentUser?.id;

  // ─── تحميل الإشعارات من Supabase ───
  Future<void> loadNotifications() async {
    final userId = _userId;
    if (userId == null) {
      _loadDemoNotifications();
      return;
    }

    try {
      final rows = await _client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);

      if ((rows as List<dynamic>).isEmpty) {
        _loadDemoNotifications();
        return;
      }

      final notifications = rows.map((row) {
        return AppNotificationEntity(
          id: row['id'] as String,
          title: row['title'] as String? ?? '',
          body: row['body'] as String? ?? '',
          type: _parseNotificationType(row['type'] as String? ?? 'system'),
          targetId: null,
          isRead: row['is_read'] as bool? ?? false,
          createdAt: row['created_at'] != null
              ? DateTime.parse(row['created_at'] as String)
              : DateTime.now(),
        );
      }).toList();

      if (!isClosed) emit(NotificationsLoaded(notifications: notifications));
    } catch (e) {
      debugPrint('NotificationsCubit.loadNotifications error: $e');
      if (!isClosed) _loadDemoNotifications();
    }
  }

  // ─── تحديد إشعار كمقروء ───
  Future<void> markAsRead(String id) async {
    if (state is! NotificationsLoaded) return;

    final current = (state as NotificationsLoaded).notifications;
    final updated = current.map((n) {
      if (n.id == id) return n.copyWith(isRead: true);
      return n;
    }).toList();
    emit(NotificationsLoaded(notifications: updated));

    // حفظ في Supabase
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', id);
    } catch (e) {
      debugPrint('NotificationsCubit.markAsRead error: $e');
    }
  }

  // ─── تحديد الكل كمقروء ───
  Future<void> markAllAsRead() async {
    if (state is! NotificationsLoaded) return;

    final current = (state as NotificationsLoaded).notifications;
    final updated = current.map((n) => n.copyWith(isRead: true)).toList();
    emit(NotificationsLoaded(notifications: updated));

    // حفظ في Supabase
    final userId = _userId;
    if (userId != null) {
      try {
        await _client
            .from('notifications')
            .update({'is_read': true})
            .eq('user_id', userId)
            .eq('is_read', false);
      } catch (e) {
        debugPrint('NotificationsCubit.markAllAsRead error: $e');
      }
    }
  }

  // ─── إضافة إشعار جديد ───
  Future<void> addNotification({
    required String title,
    required String body,
    required NotificationType type,
    String? targetId,
  }) async {
    final newId = const Uuid().v4();
    final newNotif = AppNotificationEntity(
      id: newId,
      title: title,
      body: body,
      type: type,
      targetId: targetId,
      isRead: false,
      createdAt: DateTime.now(),
    );

    if (state is NotificationsLoaded) {
      final current = (state as NotificationsLoaded).notifications;
      emit(NotificationsLoaded(notifications: [newNotif, ...current]));
    } else {
      emit(NotificationsLoaded(notifications: [newNotif]));
    }

    // حفظ في Supabase
    final userId = _userId;
    if (userId != null) {
      try {
        await _client.from('notifications').insert({
          'id': newId,
          'user_id': userId,
          'title': title,
          'body': body,
          'type': type.code,
          'is_read': false,
        });
      } catch (e) {
        debugPrint('NotificationsCubit.addNotification error: $e');
      }
    }
  }

  // ─── بيانات تجريبية ───
  void _loadDemoNotifications() {
    if (isClosed) return;
    final sampleNotifications = [
      AppNotificationEntity(
        id: const Uuid().v4(),
        title: 'الطلب في الطريق إليك! 🛵',
        body: 'كابتن سعد استلم وجبتك الطازجة وهو متوجه إلى عنوانك الآن.',
        type: NotificationType.orderStatus,
        targetId: '1042',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      AppNotificationEntity(
        id: const Uuid().v4(),
        title: 'عرض نهاية الأسبوع الحصري 🔥',
        body: 'احصل على خصم 20% على جميع أطباق المشاوي العائلية بكود WEEKEND20.',
        type: NotificationType.promotion,
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AppNotificationEntity(
        id: const Uuid().v4(),
        title: 'تم إيداع كاش باك في محفظتك 💰',
        body: 'تمت إضافة 15.00 ر.س رصيد مجاني في محفظتك الإلكترونية.',
        type: NotificationType.wallet,
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      AppNotificationEntity(
        id: const Uuid().v4(),
        title: 'تم قبول طلبك بنجاح ✅',
        body: 'بدأ شيف المطبخ في تحضير طلبك برقم #1041.',
        type: NotificationType.orderStatus,
        targetId: '1041',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];

    emit(NotificationsLoaded(notifications: sampleNotifications));
  }

  NotificationType _parseNotificationType(String type) {
    switch (type) {
      case 'order_status':
        return NotificationType.orderStatus;
      case 'promotion':
        return NotificationType.promotion;
      case 'wallet':
        return NotificationType.wallet;
      default:
        return NotificationType.system;
    }
  }
}
