import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/promotion_entity.dart';

abstract class PromotionsState extends Equatable {
  const PromotionsState();

  @override
  List<Object?> get props => [];
}

class PromotionsInitial extends PromotionsState {
  const PromotionsInitial();
}

class PromotionsLoaded extends PromotionsState {
  final List<PromotionEntity> promotions;

  const PromotionsLoaded({required this.promotions});

  List<PromotionEntity> get activePromotions =>
      promotions.where((p) => p.isActive).toList();

  @override
  List<Object?> get props => [promotions];
}

class PromotionsCubit extends Cubit<PromotionsState> {
  final SupabaseClient _client;

  PromotionsCubit({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client,
        super(const PromotionsInitial()) {
    loadPromotions();
  }

  // ─── تحميل العروض من Supabase ───
  Future<void> loadPromotions() async {
    try {
      final rows = await _client
          .from('promotions')
          .select()
          .order('created_at', ascending: false);

      if ((rows as List<dynamic>).isEmpty) {
        _loadDemoPromotions();
        return;
      }

      final promotions = rows.map((row) {
        return PromotionEntity(
          id: row['id'] as String,
          title: row['title'] as String? ?? 'عرض',
          description: row['description'] as String? ?? '',
          promoCode: row['promo_code'] as String? ?? '',
          type: _parsePromoType(row['type'] as String? ?? 'percentage'),
          value: (row['value'] as num?)?.toDouble() ?? 0.0,
          minOrderAmount: (row['min_order_amount'] as num?)?.toDouble() ?? 0.0,
          isActive: row['is_active'] as bool? ?? true,
          startDate: row['start_date'] != null
              ? DateTime.parse(row['start_date'] as String)
              : DateTime.now(),
          endDate: row['end_date'] != null
              ? DateTime.parse(row['end_date'] as String)
              : DateTime.now().add(const Duration(days: 30)),
        );
      }).toList();

      if (!isClosed) emit(PromotionsLoaded(promotions: promotions));
    } catch (e) {
      debugPrint('PromotionsCubit.loadPromotions error: $e');
      if (!isClosed) _loadDemoPromotions();
    }
  }

  // ─── تبديل حالة العرض (تفعيل/تعطيل) ───
  Future<void> togglePromotionStatus(String id) async {
    if (state is! PromotionsLoaded) return;

    final current = (state as PromotionsLoaded).promotions;
    bool? newStatus;
    final updated = current.map((p) {
      if (p.id == id) {
        newStatus = !p.isActive;
        return p.copyWith(isActive: newStatus);
      }
      return p;
    }).toList();
    emit(PromotionsLoaded(promotions: updated));

    // حفظ في Supabase
    if (newStatus != null) {
      try {
        await _client
            .from('promotions')
            .update({'is_active': newStatus})
            .eq('id', id);
      } catch (e) {
        debugPrint('PromotionsCubit.togglePromotionStatus error: $e');
      }
    }
  }

  // ─── إضافة عرض جديد ───
  Future<void> addPromotion(PromotionEntity promo) async {
    if (state is PromotionsLoaded) {
      final current = (state as PromotionsLoaded).promotions;
      emit(PromotionsLoaded(promotions: [promo, ...current]));
    }

    // حفظ في Supabase
    try {
      await _client.from('promotions').insert({
        'id': promo.id,
        'title': promo.title,
        'description': promo.description,
        'promo_code': promo.promoCode,
        'type': promo.type.code,
        'value': promo.value,
        'min_order_amount': promo.minOrderAmount,
        'is_active': promo.isActive,
        'start_date': promo.startDate.toIso8601String(),
        'end_date': promo.endDate.toIso8601String(),
      });
    } catch (e) {
      debugPrint('PromotionsCubit.addPromotion error: $e');
    }
  }

  // ─── حذف عرض ───
  Future<void> deletePromotion(String id) async {
    if (state is PromotionsLoaded) {
      final current = (state as PromotionsLoaded).promotions;
      final updated = current.where((p) => p.id != id).toList();
      emit(PromotionsLoaded(promotions: updated));
    }

    // حذف من Supabase
    try {
      await _client.from('promotions').delete().eq('id', id);
    } catch (e) {
      debugPrint('PromotionsCubit.deletePromotion error: $e');
    }
  }

  // ─── بيانات تجريبية ───
  void _loadDemoPromotions() {
    if (isClosed) return;
    final samplePromotions = [
      PromotionEntity(
        id: const Uuid().v4(),
        title: 'عرض الترحيب للعملاء الجدد 🎉',
        description: 'خصم 10% على أول طلب من مطعمنا',
        promoCode: 'WELCOME10',
        type: PromotionType.firstOrder,
        value: 10.0,
        minOrderAmount: 40.0,
        isActive: true,
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 90)),
      ),
      PromotionEntity(
        id: const Uuid().v4(),
        title: 'عرض نهاية الأسبوع 🔥',
        description: 'خصم 20% على جميع أطباق المشاوي العائلية',
        promoCode: 'WEEKEND20',
        type: PromotionType.percentage,
        value: 20.0,
        minOrderAmount: 80.0,
        isActive: true,
        startDate: DateTime.now().subtract(const Duration(days: 2)),
        endDate: DateTime.now().add(const Duration(days: 30)),
      ),
      PromotionEntity(
        id: const Uuid().v4(),
        title: 'عرض برجر 1+1 مجاناً (BOGO) 🍔',
        description: 'اشتري أي برجر دبل واحصل على الثاني مجاناً',
        promoCode: 'BOGO2025',
        type: PromotionType.bogo,
        value: 100.0,
        minOrderAmount: 45.0,
        isActive: true,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 14)),
      ),
      PromotionEntity(
        id: const Uuid().v4(),
        title: 'توصيل مجاني للطلبات الكبيرة 🚚',
        description: 'توصيل مجاني لجميع الطلبات التي تتجاوز 100 ر.س',
        promoCode: 'FREESHIP',
        type: PromotionType.freeDelivery,
        value: 15.0,
        minOrderAmount: 100.0,
        isActive: true,
        startDate: DateTime.now().subtract(const Duration(days: 30)),
        endDate: DateTime.now().add(const Duration(days: 180)),
      ),
    ];

    emit(PromotionsLoaded(promotions: samplePromotions));
  }

  PromotionType _parsePromoType(String type) {
    switch (type) {
      case 'percentage':
        return PromotionType.percentage;
      case 'fixed_amount':
        return PromotionType.fixedAmount;
      case 'free_delivery':
        return PromotionType.freeDelivery;
      case 'bogo':
        return PromotionType.bogo;
      case 'first_order':
        return PromotionType.firstOrder;
      default:
        return PromotionType.percentage;
    }
  }
}
