import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/core/widgets/app_text_field.dart';
import '../cubits/reviews_cubit.dart';
import '../../domain/entities/review_entity.dart';

class AddReviewDialog extends StatefulWidget {
  final String orderId;

  const AddReviewDialog({super.key, required this.orderId});

  static Future<void> show(BuildContext context, String orderId) {
    return showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<ReviewsCubit>(),
        child: AddReviewDialog(orderId: orderId),
      ),
    );
  }

  @override
  State<AddReviewDialog> createState() => _AddReviewDialogState();
}

class _AddReviewDialogState extends State<AddReviewDialog> {
  double _foodRating = 5.0;
  double _deliveryRating = 5.0;
  final TextEditingController _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Row(
        children: [
          Icon(Icons.rate_review_rounded, color: AppColors.secondary),
          SizedBox(width: 8),
          Text('تقييم التجربة والوجبة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('كيف كان مستوى جودة الطعام والمذاق؟', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 6),
            RatingBar.builder(
              initialRating: _foodRating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemPadding: const EdgeInsets.symmetric(horizontal: 2.0),
              itemBuilder: (context, _) => const Icon(Icons.star_rounded, color: Colors.amber),
              onRatingUpdate: (rating) => setState(() => _foodRating = rating),
            ),
            const SizedBox(height: 16),

            const Text('كيف كانت سرعة التوصيل وتعامل الكابتن؟', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 6),
            RatingBar.builder(
              initialRating: _deliveryRating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemPadding: const EdgeInsets.symmetric(horizontal: 2.0),
              itemBuilder: (context, _) => const Icon(Icons.star_rounded, color: Colors.amber),
              onRatingUpdate: (rating) => setState(() => _deliveryRating = rating),
            ),
            const SizedBox(height: 16),

            AppTextField(
              controller: _commentCtrl,
              hint: 'شاركنا رأيك أو ملاحظاتك الإيجابية والمقترحات...',
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('لاحقاً'),
        ),
        AppButton(
          text: 'إرسال التقييم ⭐',
          onPressed: () {
            if (_commentCtrl.text.isNotEmpty) {
              final review = ReviewEntity(
                id: const Uuid().v4(),
                orderId: widget.orderId,
                customerName: 'أنت',
                foodRating: _foodRating,
                deliveryRating: _deliveryRating,
                comment: _commentCtrl.text.trim(),
                createdAt: DateTime.now(),
              );

              context.read<ReviewsCubit>().addReview(review);
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('شكراً لتقييمك الرائع! تم حفظ مراجعتك بنجاح 🎉'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        ),
      ],
    );
  }
}
