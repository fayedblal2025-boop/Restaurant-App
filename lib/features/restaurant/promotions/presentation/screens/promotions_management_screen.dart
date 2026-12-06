import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';
import 'package:uuid/uuid.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/core/widgets/app_empty_state.dart';
import 'package:restaurant_app/core/widgets/app_text_field.dart';
import '../cubits/promotions_cubit.dart';
import '../../domain/entities/promotion_entity.dart';

class PromotionsManagementScreen extends StatelessWidget {
  const PromotionsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('إدارة العروض الترويجية والكوبونات', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocBuilder<PromotionsCubit, PromotionsState>(
        builder: (context, state) {
          if (state is PromotionsLoaded) {
            final promos = state.promotions;
            if (promos.isEmpty) {
              return const AppEmptyState(
                title: 'لا توجد عروض حالياً',
                subtitle: 'قم بإضافة كود خصم أو عرض ترويجي جديد لزيادة المبيعات',
                icon: Icons.local_offer_outlined,
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: promos.length,
              itemBuilder: (context, index) {
                final promo = promos[index];
                return FadeInUp(
                  duration: const Duration(milliseconds: 250),
                  child: _promoCard(context, promo, isDark),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('إنشاء عرض جديد', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _showAddPromoDialog(context),
      ),
    );
  }

  Widget _promoCard(BuildContext context, PromotionEntity promo, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: promo.isActive
              ? AppColors.primary.withValues(alpha: 0.4)
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: promo.isActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(promo.type.iconEmoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Text(
                    promo.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
              Switch(
                value: promo.isActive,
                activeThumbColor: AppColors.success,
                onChanged: (val) {
                  context.read<PromotionsCubit>().togglePromotionStatus(promo.id);
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            promo.description,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 12),

          // Code chip & Minimum Order
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.copy_rounded, size: 14, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      promo.promoCode,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'الحد الأدنى: ${promo.minOrderAmount.toStringAsFixed(0)} ر.س',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
                onPressed: () {
                  context.read<PromotionsCubit>().deletePromotion(promo.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddPromoDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final valueCtrl = TextEditingController(text: '15');
    final minOrderCtrl = TextEditingController(text: '50');
    PromotionType selectedType = PromotionType.percentage;
    final cubit = context.read<PromotionsCubit>();

    showDialog(
      context: context,
      builder: (dCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('إضافة عرض ترويجي جديد'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppTextField(controller: titleCtrl, hint: 'عنوان العرض (مثال: خصم الصيف)'),
                    const SizedBox(height: 10),
                    AppTextField(controller: codeCtrl, hint: 'كود الكوبون (مثال: SUMMER20)'),
                    const SizedBox(height: 10),
                    AppTextField(controller: descCtrl, hint: 'وصف العرض والشروط'),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<PromotionType>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(labelText: 'نوع العرض', border: OutlineInputBorder()),
                      items: PromotionType.values.map((t) {
                        return DropdownMenuItem(value: t, child: Text('${t.iconEmoji} ${t.titleAr}'));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedType = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    AppTextField(controller: valueCtrl, hint: 'قيمة الخصم (مثال: 15)', keyboardType: TextInputType.number),
                    const SizedBox(height: 10),
                    AppTextField(controller: minOrderCtrl, hint: 'الحد الأدنى للطلب (ر.س)', keyboardType: TextInputType.number),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('إلغاء')),
                AppButton(
                  text: 'حفظ ونشر العرض 🎉',
                  onPressed: () {
                    if (titleCtrl.text.isNotEmpty && codeCtrl.text.isNotEmpty) {
                      cubit.addPromotion(
                        PromotionEntity(
                          id: const Uuid().v4(),
                          title: titleCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          promoCode: codeCtrl.text.trim().toUpperCase(),
                          type: selectedType,
                          value: double.tryParse(valueCtrl.text.trim()) ?? 10.0,
                          minOrderAmount: double.tryParse(minOrderCtrl.text.trim()) ?? 0.0,
                          isActive: true,
                          startDate: DateTime.now(),
                          endDate: DateTime.now().add(const Duration(days: 30)),
                        ),
                      );
                      Navigator.pop(dCtx);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
