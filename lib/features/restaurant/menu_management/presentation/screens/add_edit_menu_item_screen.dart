import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/core/widgets/app_text_field.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/menu_item_entity.dart';
import '../cubits/category_cubit.dart';
import '../cubits/category_state.dart';
import '../cubits/menu_cubit.dart';

class AddEditMenuItemScreen extends StatefulWidget {
  final MenuItemEntity? itemToEdit;

  const AddEditMenuItemScreen({super.key, this.itemToEdit});

  @override
  State<AddEditMenuItemScreen> createState() => _AddEditMenuItemScreenState();
}

class _AddEditMenuItemScreenState extends State<AddEditMenuItemScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _discountedPriceController;
  late TextEditingController _caloriesController;
  late TextEditingController _prepTimeController;

  String? _selectedCategoryId;
  bool _isAvailable = true;
  bool _isFeatured = false;
  File? _selectedImageFile;
  String? _existingImageUrl;

  final List<String> _commonAllergens = [
    'جلوتين',
    'ألبان',
    'مكسرات',
    'بيض',
    'مأكولات بحرية',
    'صويا',
    'سمسم',
  ];
  final Set<String> _selectedAllergens = {};

  final List<ItemAddonEntity> _addons = [];
  final TextEditingController _addonNameController = TextEditingController();
  final TextEditingController _addonPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;
    _nameController = TextEditingController(text: item?.name ?? '');
    _descController = TextEditingController(text: item?.description ?? '');
    _priceController = TextEditingController(text: item != null ? item.price.toString() : '');
    _discountedPriceController = TextEditingController(
        text: item?.discountedPrice != null ? item!.discountedPrice.toString() : '');
    _caloriesController = TextEditingController(
        text: item?.calories != null ? item!.calories.toString() : '');
    _prepTimeController = TextEditingController(
        text: (item?.preparationTimeMinutes ?? 15).toString());

    _selectedCategoryId = item?.categoryId;
    _isAvailable = item?.isAvailable ?? true;
    _isFeatured = item?.isFeatured ?? false;
    _existingImageUrl = item?.imageUrl;

    if (item != null) {
      _selectedAllergens.addAll(item.allergies);
      _addons.addAll(item.addons);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _discountedPriceController.dispose();
    _caloriesController.dispose();
    _prepTimeController.dispose();
    _addonNameController.dispose();
    _addonPriceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _selectedImageFile = File(picked.path);
      });
    }
  }

  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
                title: const Text('المعرض'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
                title: const Text('الكاميرا'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _addAddon() {
    final name = _addonNameController.text.trim();
    final price = double.tryParse(_addonPriceController.text.trim()) ?? 0.0;
    if (name.isNotEmpty) {
      setState(() {
        _addons.add(ItemAddonEntity(
          id: const Uuid().v4(),
          name: name,
          price: price,
        ));
        _addonNameController.clear();
        _addonPriceController.clear();
      });
    }
  }

  void _saveItem() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار فئة الوجبة'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final name = _nameController.text.trim();
    final desc = _descController.text.trim();
    final price = double.parse(_priceController.text.trim());
    final discPrice = double.tryParse(_discountedPriceController.text.trim());
    final calories = int.tryParse(_caloriesController.text.trim());
    final prepTime = int.tryParse(_prepTimeController.text.trim()) ?? 15;

    if (widget.itemToEdit == null) {
      final newItem = MenuItemEntity(
        id: const Uuid().v4(),
        categoryId: _selectedCategoryId!,
        name: name,
        description: desc,
        price: price,
        discountedPrice: discPrice,
        imageUrl: _existingImageUrl,
        calories: calories,
        preparationTimeMinutes: prepTime,
        isAvailable: _isAvailable,
        isFeatured: _isFeatured,
        allergies: _selectedAllergens.toList(),
        addons: _addons,
        createdAt: DateTime.now(),
      );
      context.read<MenuCubit>().addMenuItem(newItem, imageFile: _selectedImageFile);
    } else {
      final updatedItem = MenuItemEntity(
        id: widget.itemToEdit!.id,
        restaurantId: widget.itemToEdit!.restaurantId,
        categoryId: _selectedCategoryId!,
        name: name,
        description: desc,
        price: price,
        discountedPrice: discPrice,
        imageUrl: _existingImageUrl,
        calories: calories,
        preparationTimeMinutes: prepTime,
        isAvailable: _isAvailable,
        isFeatured: _isFeatured,
        allergies: _selectedAllergens.toList(),
        addons: _addons,
        rating: widget.itemToEdit!.rating,
        reviewsCount: widget.itemToEdit!.reviewsCount,
        createdAt: widget.itemToEdit!.createdAt,
      );
      context.read<MenuCubit>().updateMenuItem(updatedItem, imageFile: _selectedImageFile);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isEditing = widget.itemToEdit != null;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(
          isEditing ? 'تعديل الوجبة' : 'إضافة وجبة جديدة',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Image Picker Banner ───
              Center(
                child: GestureDetector(
                  onTap: _showImageSourcePicker,
                  child: Container(
                    width: double.infinity,
                    height: 190,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                        width: 1.5,
                      ),
                      image: _selectedImageFile != null
                          ? DecorationImage(
                              image: FileImage(_selectedImageFile!),
                              fit: BoxFit.cover,
                            )
                          : (_existingImageUrl != null
                              ? DecorationImage(
                                  image: NetworkImage(_existingImageUrl!),
                                  fit: BoxFit.cover,
                                )
                              : null),
                    ),
                    child: (_selectedImageFile == null && _existingImageUrl == null)
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add_a_photo_outlined,
                                    size: 36, color: AppColors.primary),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'اضغط لإضافة صورة للوجبة',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          )
                        : Align(
                            alignment: Alignment.bottomRight,
                            child: Container(
                              margin: const EdgeInsets.all(12),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit, size: 16, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text(
                                    'تغيير الصورة',
                                    style: TextStyle(color: Colors.white, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ─── Basic Info ───
              AppTextField(
                controller: _nameController,
                label: 'اسم الوجبة *',
                hint: 'مثال: برجر دجاج مقرمش سوبريم',
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'يرجى إدخال اسم الوجبة' : null,
              ),
              const SizedBox(height: 14),

              // ─── Category Selection ───
              BlocBuilder<CategoryCubit, CategoryState>(
                builder: (context, state) {
                  List<CategoryEntity> categories = [];
                  if (state is CategoryLoaded) {
                    categories = state.categories;
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الفئة *',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.inputFillDark
                              : AppColors.inputFillLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedCategoryId,
                            hint: const Text('اختر الفئة التابعة لها الوجبة'),
                            items: categories.map((cat) {
                              return DropdownMenuItem<String>(
                                value: cat.id,
                                child: Text(cat.name),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setState(() {
                                _selectedCategoryId = val;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),

              AppTextField(
                controller: _descController,
                label: 'وصف الوجبة والمكونات',
                hint: 'اكتب وصفاً جذاباً وتفصيلياً لمكونات الوجبة...',
                maxLines: 3,
              ),
              const SizedBox(height: 14),

              // ─── Prices & Time ───
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _priceController,
                      label: 'السعر الأساسي * (ر.س)',
                      hint: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'مطلوب';
                        if (double.tryParse(val.trim()) == null) return 'رقم غير صحيح';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _discountedPriceController,
                      label: 'سعر الخصم (اختياري)',
                      hint: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _caloriesController,
                      label: 'السعرات الحرارية (kcal)',
                      hint: 'مثال: 550',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _prepTimeController,
                      label: 'وقت التحضير (دقيقة)',
                      hint: '15',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ─── Toggles ───
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('متوفر للطلب (موجود بالمخزون)'),
                      subtitle: Text(
                        _isAvailable ? 'يمكن للعملاء طلبه' : 'نفذت الكمية حالياً',
                        style: TextStyle(
                          fontSize: 12,
                          color: _isAvailable ? AppColors.success : AppColors.error,
                        ),
                      ),
                      value: _isAvailable,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) => setState(() => _isAvailable = val),
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('وجبة مميزة (تظهر في الواجهة الأولى)'),
                      value: _isFeatured,
                      activeThumbColor: AppColors.secondary,
                      onChanged: (val) => setState(() => _isFeatured = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ─── Allergens ───
              Text(
                'مسببات الحساسية',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _commonAllergens.map((allergen) {
                  final isSelected = _selectedAllergens.contains(allergen);
                  return FilterChip(
                    label: Text(allergen),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? Colors.white70 : Colors.black87),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedAllergens.add(allergen);
                        } else {
                          _selectedAllergens.remove(allergen);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // ─── Addons & Extras Builder ───
              Text(
                'الإضافات والخيارات الاختيارية',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: AppTextField(
                      controller: _addonNameController,
                      hint: 'اسم الإضافة (مثال: جبنة إضافية)',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: AppTextField(
                      controller: _addonPriceController,
                      hint: 'السعر',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    icon: const Icon(Icons.add, color: Colors.white),
                    onPressed: _addAddon,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_addons.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _addons.length,
                  itemBuilder: (context, index) {
                    final addon = _addons[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 6),
                      child: ListTile(
                        dense: true,
                        title: Text(addon.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '+${addon.price.toStringAsFixed(2)} ر.س',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.secondary,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: AppColors.error, size: 20),
                              onPressed: () {
                                setState(() {
                                  _addons.removeAt(index);
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 32),

              // ─── Save Button ───
              AppButton(
                text: isEditing ? 'حفظ تعديلات الوجبة' : 'إضافة الوجبة للقائمة',
                onPressed: _saveItem,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
