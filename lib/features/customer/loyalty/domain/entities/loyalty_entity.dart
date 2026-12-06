import 'package:equatable/equatable.dart';

enum LoyaltyTier {
  silver('الفضي', 0, 500, '🥈'),
  gold('الذهبي', 500, 1500, '🥇'),
  platinum('البلاتيني', 1500, 99999, '👑');

  final String nameAr;
  final int minPoints;
  final int maxPoints;
  final String icon;

  const LoyaltyTier(this.nameAr, this.minPoints, this.maxPoints, this.icon);
}

class LoyaltyRewardEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final int pointsRequired;
  final double discountAmount;
  final bool isRedeemed;

  const LoyaltyRewardEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.pointsRequired,
    required this.discountAmount,
    this.isRedeemed = false,
  });

  @override
  List<Object?> get props => [id, title, description, pointsRequired, discountAmount, isRedeemed];
}

class LoyaltyEntity extends Equatable {
  final String userId;
  final int totalPoints;
  final LoyaltyTier tier;
  final List<LoyaltyRewardEntity> availableRewards;

  const LoyaltyEntity({
    required this.userId,
    required this.totalPoints,
    required this.tier,
    this.availableRewards = const [],
  });

  double get progressToNextTier {
    if (tier == LoyaltyTier.platinum) return 1.0;
    final range = tier.maxPoints - tier.minPoints;
    final currentInRange = totalPoints - tier.minPoints;
    return (currentInRange / range).clamp(0.0, 1.0);
  }

  int get pointsToNextTier {
    if (tier == LoyaltyTier.platinum) return 0;
    return tier.maxPoints - totalPoints;
  }

  LoyaltyEntity copyWith({
    String? userId,
    int? totalPoints,
    LoyaltyTier? tier,
    List<LoyaltyRewardEntity>? availableRewards,
  }) {
    return LoyaltyEntity(
      userId: userId ?? this.userId,
      totalPoints: totalPoints ?? this.totalPoints,
      tier: tier ?? this.tier,
      availableRewards: availableRewards ?? this.availableRewards,
    );
  }

  @override
  List<Object?> get props => [userId, totalPoints, tier, availableRewards];
}
