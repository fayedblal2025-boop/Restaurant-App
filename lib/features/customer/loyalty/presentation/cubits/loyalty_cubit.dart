import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/loyalty_entity.dart';

abstract class LoyaltyState extends Equatable {
  const LoyaltyState();

  @override
  List<Object?> get props => [];
}

class LoyaltyInitial extends LoyaltyState {
  const LoyaltyInitial();
}

class LoyaltyLoading extends LoyaltyState {
  const LoyaltyLoading();
}

class LoyaltyLoaded extends LoyaltyState {
  final LoyaltyEntity loyalty;

  const LoyaltyLoaded({required this.loyalty});

  @override
  List<Object?> get props => [loyalty];
}

class LoyaltyCubit extends Cubit<LoyaltyState> {
  final SupabaseClient _client;

  LoyaltyCubit({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client,
        super(const LoyaltyInitial()) {
    loadLoyalty();
  }

  String? get _userId => _client.auth.currentUser?.id;

  // ─── تحميل بيانات الولاء من Supabase ───
  Future<void> loadLoyalty() async {
    emit(const LoyaltyLoading());

    final userId = _userId;
    if (userId == null) {
      _loadDemoLoyalty();
      return;
    }

    try {
      // جلب نقاط الولاء للمستخدم
      final pointsRow = await _client
          .from('loyalty_points')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      int totalPoints = 100;
      LoyaltyTier tier = LoyaltyTier.silver;

      if (pointsRow != null) {
        totalPoints = (pointsRow['total_points'] as num).toInt();
        tier = _parseTier(pointsRow['tier'] as String? ?? 'silver');
      }

      // جلب المكافآت المتاحة
      final rewardsRows = await _client
          .from('loyalty_rewards')
          .select()
          .eq('is_active', true)
          .order('points_required', ascending: true);

      final rewards = (rewardsRows as List<dynamic>).map((row) {
        return LoyaltyRewardEntity(
          id: row['id'] as String,
          title: row['title'] as String? ?? 'مكافأة',
          description: row['description'] as String? ?? '',
          pointsRequired: (row['points_required'] as num).toInt(),
          discountAmount: (row['discount_amount'] as num).toDouble(),
        );
      }).toList();

      emit(LoyaltyLoaded(
        loyalty: LoyaltyEntity(
          userId: userId,
          totalPoints: totalPoints,
          tier: tier,
          availableRewards: rewards.isNotEmpty ? rewards : _defaultRewards,
        ),
      ));
    } catch (e) {
      debugPrint('LoyaltyCubit.loadLoyalty error: $e');
      _loadDemoLoyalty();
    }
  }

  // ─── إضافة نقاط ───
  Future<void> addPoints(int points) async {
    if (state is! LoyaltyLoaded || points <= 0) return;

    final current = (state as LoyaltyLoaded).loyalty;
    final newTotal = current.totalPoints + points;

    LoyaltyTier newTier = current.tier;
    if (newTotal >= LoyaltyTier.platinum.minPoints) {
      newTier = LoyaltyTier.platinum;
    } else if (newTotal >= LoyaltyTier.gold.minPoints) {
      newTier = LoyaltyTier.gold;
    }

    // تحديث UI فوراً
    final updated = current.copyWith(totalPoints: newTotal, tier: newTier);
    emit(LoyaltyLoaded(loyalty: updated));

    // حفظ في Supabase
    final userId = _userId;
    if (userId != null) {
      try {
        await _client
            .from('loyalty_points')
            .update({
              'total_points': newTotal,
              'tier': newTier.name,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', userId);
      } catch (e) {
        debugPrint('LoyaltyCubit.addPoints error: $e');
      }
    }
  }

  // ─── استبدال مكافأة ───
  Future<bool> redeemReward(String rewardId) async {
    if (state is! LoyaltyLoaded) return false;

    final current = (state as LoyaltyLoaded).loyalty;
    final rewardIndex = current.availableRewards.indexWhere((r) => r.id == rewardId);

    if (rewardIndex == -1) return false;

    final reward = current.availableRewards[rewardIndex];
    if (current.totalPoints < reward.pointsRequired) return false;

    final newTotal = current.totalPoints - reward.pointsRequired;
    final updatedRewards = List<LoyaltyRewardEntity>.from(current.availableRewards);
    updatedRewards[rewardIndex] = LoyaltyRewardEntity(
      id: reward.id,
      title: reward.title,
      description: reward.description,
      pointsRequired: reward.pointsRequired,
      discountAmount: reward.discountAmount,
      isRedeemed: true,
    );

    emit(LoyaltyLoaded(
      loyalty: current.copyWith(
        totalPoints: newTotal,
        availableRewards: updatedRewards,
      ),
    ));

    // حفظ في Supabase
    final userId = _userId;
    if (userId != null) {
      try {
        LoyaltyTier newTier = LoyaltyTier.silver;
        if (newTotal >= LoyaltyTier.platinum.minPoints) {
          newTier = LoyaltyTier.platinum;
        } else if (newTotal >= LoyaltyTier.gold.minPoints) {
          newTier = LoyaltyTier.gold;
        }

        await _client
            .from('loyalty_points')
            .update({
              'total_points': newTotal,
              'tier': newTier.name,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', userId);
      } catch (e) {
        debugPrint('LoyaltyCubit.redeemReward error: $e');
      }
    }

    return true;
  }

  // ─── بيانات تجريبية ───
  void _loadDemoLoyalty() {
    emit(LoyaltyLoaded(
      loyalty: LoyaltyEntity(
        userId: 'current-user',
        totalPoints: 680,
        tier: LoyaltyTier.gold,
        availableRewards: _defaultRewards,
      ),
    ));
  }

  static final List<LoyaltyRewardEntity> _defaultRewards = const [
    LoyaltyRewardEntity(
      id: 'reward-1',
      title: 'قسيمة خصم 15 ر.س',
      description: 'خصم مباشر على أي طلب بقيمة 50 ر.س فما فوق',
      pointsRequired: 150,
      discountAmount: 15.0,
    ),
    LoyaltyRewardEntity(
      id: 'reward-2',
      title: 'وجبة مقبلات مجانية 🍟',
      description: 'بطاطس مقلية كريسبي أو حلقات بصل مجاناً',
      pointsRequired: 250,
      discountAmount: 22.0,
    ),
    LoyaltyRewardEntity(
      id: 'reward-3',
      title: 'قسيمة خصم 50 ر.س 🔥',
      description: 'خصم عائلي مميز للطلبات فوق 150 ر.س',
      pointsRequired: 500,
      discountAmount: 50.0,
    ),
  ];

  LoyaltyTier _parseTier(String tier) {
    switch (tier) {
      case 'gold':
        return LoyaltyTier.gold;
      case 'platinum':
        return LoyaltyTier.platinum;
      default:
        return LoyaltyTier.silver;
    }
  }
}
