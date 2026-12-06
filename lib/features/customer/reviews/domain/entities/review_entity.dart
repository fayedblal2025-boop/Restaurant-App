import 'package:equatable/equatable.dart';

class ReviewEntity extends Equatable {
  final String id;
  final String orderId;
  final String customerName;
  final String? customerAvatarUrl;
  final double foodRating; // 1.0 to 5.0
  final double deliveryRating; // 1.0 to 5.0
  final String comment;
  final DateTime createdAt;

  const ReviewEntity({
    required this.id,
    required this.orderId,
    required this.customerName,
    this.customerAvatarUrl,
    required this.foodRating,
    required this.deliveryRating,
    required this.comment,
    required this.createdAt,
  });

  double get averageRating => (foodRating + deliveryRating) / 2.0;

  @override
  List<Object?> get props => [
        id,
        orderId,
        customerName,
        customerAvatarUrl,
        foodRating,
        deliveryRating,
        comment,
        createdAt,
      ];
}
