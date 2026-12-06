import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/core/widgets/app_text_field.dart';
import '../../domain/entities/category_entity.dart';
import '../cubits/category_cubit.dart';

class CategoryDialog extends StatefulWidget {
  final CategoryEntity? categoryToEdit;

  const CategoryDialog({super.key, this.categoryToEdit});

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _sortOrderController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.categoryToEdit?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.categoryToEdit?.description ?? '');
    _sortOrderController = TextEditingController(
        text: (widget.categoryToEdit?.sortOrder ?? 0).toString());
    _isActive = widget.categoryToEdit?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();
      final description = _descriptionController.text.trim();
      final sortOrder = int.tryParse(_sortOrderController.text.trim()) ?? 0;

      if (widget.categoryToEdit == null) {
        final newCategory = CategoryEntity(
          id: const Uuid().v4(),
          name: name,
          description: description.isNotEmpty ? description : null,
          sortOrder: sortOrder,
          isActive: _isActive,
          createdAt: DateTime.now(),
        );
        context.read<CategoryCubit>().addCategory(newCategory);
      } else {
        final updatedCategory = CategoryEntity(
          id: widget.categoryToEdit!.id,
          restaurantId: widget.categoryToEdit!.restaurantId,
          name: name,
          description: description.isNotEmpty ? description : null,
          imageUrl: widget.categoryToEdit!.imageUrl,
          sortOrder: sortOrder,
          isActive: _isActive,
          createdAt: widget.categoryToEdit!.createdAt,
        );
        context.read<CategoryCubit>().updateCategory(updatedCategory);
      }
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isEditing = widget.categoryToEdit != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.category_rounded,
                          color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isEditing ? 'تعديل الفئة' : 'إضافة فئة جديدة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _nameController,
                  label: 'اسم الفئة *',
                  hint: 'مثال: أطباق رئيسية، مقبلات، مشروبات',
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'يرجى إدخال اسم الفئة';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _descriptionController,
                  label: 'وصف الفئة (اختياري)',
                  hint: 'نبذة قصيرة عن الأصناف المندرجة تحتها',
                  maxLines: 2,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _sortOrderController,
                  label: 'ترتيب العرض',
                  hint: '0',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Switch(
                      value: _isActive,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) => setState(() => _isActive = val),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isActive ? 'الفئة مفعّلة وظاهرة' : 'الفئة معطلة ومخفية',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: 'إلغاء',
                        variant: AppButtonVariant.outline,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        text: isEditing ? 'حفظ التعديلات' : 'إضافة',
                        onPressed: _save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
