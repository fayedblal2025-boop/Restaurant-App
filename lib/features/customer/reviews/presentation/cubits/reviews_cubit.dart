import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/review_entity.dart';

abstract class ReviewsState extends Equatable {
  const ReviewsState();

  @override
  List<Object?> get props => [];
}

class ReviewsInitial extends ReviewsState {
  const ReviewsInitial();
}

class ReviewsLoaded extends ReviewsState {
  final List<ReviewEntity> reviews;

  const ReviewsLoaded({required this.reviews});

  double get averageRating {
    if (reviews.isEmpty) return 5.0;
    final sum = reviews.fold<double>(0.0, (acc, r) => acc + r.averageRating);
    return sum / reviews.length;
  }

  @override
  List<Object?> get props => [reviews];
}

class ReviewsCubit extends Cubit<ReviewsState> {
  final SupabaseClient _client;

  ReviewsCubit({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client,
        super(const ReviewsInitial()) {
    loadReviews();
  }

  // ─── تحميل التقييمات من Supabase ───
  Future<void> loadReviews() async {
    try {
      final rows = await _client
          .from('reviews')
          .select()
          .order('created_at', ascending: false)
          .limit(50);

      if ((rows as List<dynamic>).isEmpty) {
        _loadDemoReviews();
        return;
      }

      final reviews = rows.map((row) {
        return ReviewEntity(
          id: row['id'] as String,
          orderId: row['order_id'] as String? ?? '',
          customerName: row['customer_name'] as String? ?? 'عميل',
          foodRating: (row['food_rating'] as num?)?.toDouble() ?? 5.0,
          deliveryRating: (row['delivery_rating'] as num?)?.toDouble() ?? 5.0,
          comment: row['comment'] as String? ?? '',
          createdAt: row['created_at'] != null
              ? DateTime.parse(row['created_at'] as String)
              : DateTime.now(),
        );
      }).toList();

      if (!isClosed) emit(ReviewsLoaded(reviews: reviews));
    } catch (e) {
      debugPrint('ReviewsCubit.loadReviews error: $e');
      if (!isClosed) _loadDemoReviews();
    }
  }

  // ─── إضافة تقييم جديد ───
  Future<void> addReview(ReviewEntity review) async {
    if (state is ReviewsLoaded) {
      final current = (state as ReviewsLoaded).reviews;
      emit(ReviewsLoaded(reviews: [review, ...current]));
    } else {
      emit(ReviewsLoaded(reviews: [review]));
    }

    // حفظ في Supabase
    try {
      final userId = _client.auth.currentUser?.id;
      await _client.from('reviews').insert({
        'id': review.id,
        'order_id': review.orderId,
        'customer_id': userId,
        'customer_name': review.customerName,
        'food_rating': review.foodRating,
        'delivery_rating': review.deliveryRating,
        'comment': review.comment,
      });
    } catch (e) {
      debugPrint('ReviewsCubit.addReview error: $e');
    }
  }

  // ─── بيانات تجريبية ───
  void _loadDemoReviews() {
    if (isClosed) return;
    final sampleReviews = [
      ReviewEntity(
        id: const Uuid().v4(),
        orderId: '1039',
        customerName: 'فهد العتيبي',
        foodRating: 5.0,
        deliveryRating: 5.0,
        comment: 'أفضل برجر لحم مشوي في الرياض بدون مبالغة، وصل ساخن ومقرمش في أقل من 25 دقيقة! 🍔🔥',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      ReviewEntity(
        id: const Uuid().v4(),
        orderId: '1038',
        customerName: 'سارة الشمري',
        foodRating: 5.0,
        deliveryRating: 4.5,
        comment: 'المقبلات والصلصات لذيذة جداً، والتغليف ممتاز ونظيف ومرتب. شكراً لكم.',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      ReviewEntity(
        id: const Uuid().v4(),
        orderId: '1037',
        customerName: 'عبدالرحمن الدوسري',
        foodRating: 4.5,
        deliveryRating: 5.0,
        comment: 'المندوب كان سريع ومحترم جداً، والتطبيق سلس وسهل الاستخدام.',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
    ];

    emit(ReviewsLoaded(reviews: sampleReviews));
  }
}
