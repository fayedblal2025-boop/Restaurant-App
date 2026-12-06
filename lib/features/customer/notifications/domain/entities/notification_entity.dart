import 'package:equatable/equatable.dart';

enum NotificationType {
  orderStatus('order_status', 'تحديث حالة الطلب', '📦'),
  promotion('promotion', 'عرض خاص وتخفيض', '🔥'),
  wallet('wallet', 'رصيد ومكافآت', '💰'),
  system('system', 'تنبيه النظام', '🔔');

  final String code;
  final String titleAr;
  final String iconEmoji;

  const NotificationType(this.code, this.titleAr, this.iconEmoji);
}

class AppNotificationEntity extends Equatable {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final String? targetId; // orderId or promoId
  final bool isRead;
  final DateTime createdAt;

  const AppNotificationEntity({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.targetId,
    this.isRead = false,
    required this.createdAt,
  });

  AppNotificationEntity copyWith({
    String? id,
    String? title,
    String? body,
    NotificationType? type,
    String? targetId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotificationEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      targetId: targetId ?? this.targetId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, title, body, type, targetId, isRead, createdAt];
}
