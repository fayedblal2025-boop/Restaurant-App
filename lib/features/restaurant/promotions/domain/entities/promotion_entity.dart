import 'package:equatable/equatable.dart';

enum PromotionType {
  percentage('percentage', 'نسبة خصم مئوية (%)', '🏷️'),
  fixedAmount('fixed', 'خصم مبلغ ثابت (ر.س)', '💵'),
  freeDelivery('free_delivery', 'توصيل مجاني', '🚚'),
  bogo('bogo', 'اشتري 1 واحصل على 1 مجاناً (BOGO)', '🎁'),
  firstOrder('first_order', 'خصم أول طلب للعملاء الجدد', '🎉');

  final String code;
  final String titleAr;
  final String iconEmoji;

  const PromotionType(this.code, this.titleAr, this.iconEmoji);
}

class PromotionEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String promoCode;
  final PromotionType type;
  final double value; // e.g. 15 for 15% or 20 for 20 SAR
  final double minOrderAmount;
  final bool isActive;
  final DateTime startDate;
  final DateTime endDate;

  const PromotionEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.promoCode,
    required this.type,
    required this.value,
    this.minOrderAmount = 0.0,
    this.isActive = true,
    required this.startDate,
    required this.endDate,
  });

  PromotionEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? promoCode,
    PromotionType? type,
    double? value,
    double? minOrderAmount,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return PromotionEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      promoCode: promoCode ?? this.promoCode,
      type: type ?? this.type,
      value: value ?? this.value,
      minOrderAmount: minOrderAmount ?? this.minOrderAmount,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        promoCode,
        type,
        value,
        minOrderAmount,
        isActive,
        startDate,
        endDate,
      ];
}
