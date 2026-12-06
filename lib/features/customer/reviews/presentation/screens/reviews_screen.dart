import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_empty_state.dart';
import '../cubits/reviews_cubit.dart';
import '../../domain/entities/review_entity.dart';

class ReviewsScreen extends StatelessWidget {
  const ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('آراء وتقييمات العملاء', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocBuilder<ReviewsCubit, ReviewsState>(
        builder: (context, state) {
          if (state is ReviewsLoaded) {
            final reviews = state.reviews;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ─── Score Header ───
                  FadeInDown(
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              Text(
                                state.averageRating.toStringAsFixed(1),
                                style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: AppColors.primary),
                              ),
                              const Row(
                                children: [
                                  Icon(Icons.star, color: Colors.amber, size: 20),
                                  Icon(Icons.star, color: Colors.amber, size: 20),
                                  Icon(Icons.star, color: Colors.amber, size: 20),
                                  Icon(Icons.star, color: Colors.amber, size: 20),
                                  Icon(Icons.star_half, color: Colors.amber, size: 20),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'بناءً على ${reviews.length} تقييم',
                                style: TextStyle(fontSize: 12, color: isDark ? AppColors.textHintDark : AppColors.textHintLight),
                              ),
                            ],
                          ),
                          Container(width: 1, height: 70, color: isDark ? AppColors.borderDark : AppColors.borderLight),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('🍔 جودة الطعام: 4.9 / 5', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              SizedBox(height: 8),
                              Text('🛵 سرعة التوصيل: 4.8 / 5', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              SizedBox(height: 8),
                              Text('📦 نظافة التغليف: 5.0 / 5', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ─── Reviews List ───
                  if (reviews.isEmpty)
                    const AppEmptyState(
                      title: 'لا توجد تقييمات حتى الآن',
                      subtitle: 'كن أول من يقيّم وجباتنا وخدمة التوصيل!',
                      icon: Icons.star_border_rounded,
                    )
                  else
                    ...reviews.map((r) => FadeInUp(
                          duration: const Duration(milliseconds: 250),
                          child: _reviewCard(r, isDark),
                        )),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _reviewCard(ReviewEntity review, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.secondary.withValues(alpha: 0.15),
                    child: Text(
                      review.customerName.isNotEmpty ? review.customerName[0] : 'U',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    review.customerName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    review.averageRating.toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.comment,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${review.createdAt.year}/${review.createdAt.month}/${review.createdAt.day}',
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
            ),
          ),
        ],
      ),
    );
  }
}
