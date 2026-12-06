/// حالات الطلب السبع
enum OrderStatus {
  pending('pending'),
  accepted('accepted'),
  preparing('preparing'),
  ready('ready'),
  pickedUp('picked_up'),
  onTheWay('on_the_way'),
  delivered('delivered'),
  cancelled('cancelled'),
  rejected('rejected');

  final String value;
  const OrderStatus(this.value);

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => OrderStatus.pending,
    );
  }

  /// الاسم باللغة العربية
  String get arabicName {
    switch (this) {
      case OrderStatus.pending:
        return 'قيد الانتظار';
      case OrderStatus.accepted:
        return 'تم القبول';
      case OrderStatus.preparing:
        return 'جاري التحضير';
      case OrderStatus.ready:
        return 'جاهز للاستلام';
      case OrderStatus.pickedUp:
        return 'تم الاستلام';
      case OrderStatus.onTheWay:
        return 'في الطريق';
      case OrderStatus.delivered:
        return 'تم التسليم';
      case OrderStatus.cancelled:
        return 'ملغي';
      case OrderStatus.rejected:
        return 'مرفوض';
    }
  }

  /// هل الطلب نشط (لم يكتمل أو يُلغى)؟
  bool get isActive =>
      this != OrderStatus.delivered &&
      this != OrderStatus.cancelled &&
      this != OrderStatus.rejected;

  /// هل يمكن إلغاء الطلب في هذه الحالة؟
  bool get isCancellable =>
      this == OrderStatus.pending || this == OrderStatus.accepted;

  /// الحالة التالية في التدفق
  OrderStatus? get nextStatus {
    switch (this) {
      case OrderStatus.pending:
        return OrderStatus.accepted;
      case OrderStatus.accepted:
        return OrderStatus.preparing;
      case OrderStatus.preparing:
        return OrderStatus.ready;
      case OrderStatus.ready:
        return OrderStatus.pickedUp;
      case OrderStatus.pickedUp:
        return OrderStatus.onTheWay;
      case OrderStatus.onTheWay:
        return OrderStatus.delivered;
      default:
        return null;
    }
  }

  /// نسبة التقدم (0.0 - 1.0)
  double get progress {
    switch (this) {
      case OrderStatus.pending:
        return 0.0;
      case OrderStatus.accepted:
        return 0.15;
      case OrderStatus.preparing:
        return 0.3;
      case OrderStatus.ready:
        return 0.5;
      case OrderStatus.pickedUp:
        return 0.65;
      case OrderStatus.onTheWay:
        return 0.85;
      case OrderStatus.delivered:
        return 1.0;
      case OrderStatus.cancelled:
      case OrderStatus.rejected:
        return 0.0;
    }
  }
}
