import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/core/widgets/loading_indicator.dart';
import 'package:restaurant_app/core/di/injection.dart';
import 'package:restaurant_app/features/restaurant/menu_management/domain/entities/category_entity.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/category_cubit.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/category_state.dart';

/// شاشة إدارة الفئات والتصنيفات للمطعم مع دعم CRUD كامل والصور
class CategoryManagementScreen extends StatelessWidget {
  const CategoryManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      context.read<CategoryCubit>();
      return const _CategoryManagementContent();
    } catch (_) {
      return BlocProvider(
        create: (_) => getIt<CategoryCubit>(),
        child: const _CategoryManagementContent(),
      );
    }
  }
}

class _CategoryManagementContent extends StatefulWidget {
  const _CategoryManagementContent();

  @override
  State<_CategoryManagementContent> createState() =>
      _CategoryManagementContentState();
}

class _CategoryManagementContentState
    extends State<_CategoryManagementContent> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    context.read<CategoryCubit>().loadCategories();
  }

  Future<void> _pickImage(
      ImageSource source, Function(File?) onImagePicked) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 80);
      if (picked != null) {
        onImagePicked(File(picked.path));
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImagePickerSheet(BuildContext ctx, Function(File?) onImagePicked) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'اختر صورة القسم',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppColors.primary),
                title: const Text('المعرض (Gallery)'),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _pickImage(ImageSource.gallery, onImagePicked);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: AppColors.secondary),
                title: const Text('الكاميرا (Camera)'),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _pickImage(ImageSource.camera, onImagePicked);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── حوار إضافة قسم جديد ───
  void _showAddCategoryDialog() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    File? selectedImage;
    bool isActive = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          final isDark = Theme.of(modalCtx).brightness == Brightness.dark;
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 24,
              bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
            ),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'إضافة قسم جديد',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Image picker area
                  Center(
                    child: GestureDetector(
                      onTap: () => _showImagePickerSheet(modalCtx, (file) {
                        setModalState(() => selectedImage = file);
                      }),
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? Colors.white24 : Colors.grey.shade300,
                            style: BorderStyle.solid,
                          ),
                          image: selectedImage != null
                              ? DecorationImage(
                                  image: FileImage(selectedImage!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: selectedImage == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_rounded,
                                      size: 32, color: Colors.grey.shade600),
                                  const SizedBox(height: 6),
                                  Text(
                                    'صورة القسم',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.white60
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    ),
                  ),
                  if (selectedImage != null)
                    Center(
                      child: TextButton.icon(
                        icon: const Icon(Icons.delete_outline_rounded,
                            size: 16, color: AppColors.error),
                        label: const Text('إزالة الصورة',
                            style: TextStyle(color: AppColors.error, fontSize: 12)),
                        onPressed: () => setModalState(() => selectedImage = null),
                      ),
                    ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'اسم القسم (مثال: برجر ولحوم 🍔)',
                      prefixIcon: const Icon(Icons.category_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'الوصف المختصر',
                      prefixIcon: const Icon(Icons.description_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SwitchListTile(
                    title: const Text('تفعيل القسم في قائمة الطعام'),
                    subtitle: Text(
                      isActive ? 'القسم ظاهر للعملاء' : 'القسم مخفي مؤقتاً',
                      style: TextStyle(
                        fontSize: 12,
                        color: isActive ? AppColors.success : Colors.grey,
                      ),
                    ),
                    value: isActive,
                    activeThumbColor: AppColors.success,
                    onChanged: (val) => setModalState(() => isActive = val),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 16),

                  AppButton(
                    text: 'حفظ وإضافة القسم',
                    icon: Icons.check_circle_rounded,
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('يرجى إدخال اسم القسم أولاً'),
                            backgroundColor: AppColors.warning,
                          ),
                        );
                        return;
                      }

                      final newCat = CategoryEntity(
                        id: const Uuid().v4(),
                        name: nameCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        sortOrder: 10,
                        isActive: isActive,
                        createdAt: DateTime.now(),
                      );

                      context.read<CategoryCubit>().addCategory(newCat, imageFile: selectedImage);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تمت إضافة القسم بنجاح ✅'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── حوار تعديل قسم موجود ───
  void _showEditCategoryDialog(CategoryEntity cat) {
    final nameCtrl = TextEditingController(text: cat.name);
    final descCtrl = TextEditingController(text: cat.description ?? '');
    File? selectedNewImage;
    String? currentImageUrl = cat.imageUrl;
    bool isActive = cat.isActive;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          final isDark = Theme.of(modalCtx).brightness == Brightness.dark;
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 24,
              bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
            ),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'تعديل القسم',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Image preview & edit
                  Center(
                    child: GestureDetector(
                      onTap: () => _showImagePickerSheet(modalCtx, (file) {
                        setModalState(() {
                          selectedNewImage = file;
                        });
                      }),
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? Colors.white24 : Colors.grey.shade300,
                          ),
                          image: selectedNewImage != null
                              ? DecorationImage(
                                  image: FileImage(selectedNewImage!),
                                  fit: BoxFit.cover,
                                )
                              : (currentImageUrl != null && currentImageUrl.isNotEmpty
                                  ? DecorationImage(
                                      image: NetworkImage(currentImageUrl),
                                      fit: BoxFit.cover,
                                    )
                                  : null),
                        ),
                        child: (selectedNewImage == null &&
                                (currentImageUrl == null || currentImageUrl.isEmpty))
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_rounded,
                                      size: 32, color: Colors.grey.shade600),
                                  const SizedBox(height: 6),
                                  Text(
                                    'تغيير الصورة',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.white60
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'اضغط على المربع لتغيير الصورة',
                      style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'اسم القسم',
                      prefixIcon: const Icon(Icons.category_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'الوصف المختصر',
                      prefixIcon: const Icon(Icons.description_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SwitchListTile(
                    title: const Text('تفعيل القسم'),
                    subtitle: Text(
                      isActive ? 'القسم معروض للعملاء' : 'القسم مخفي',
                      style: TextStyle(
                        fontSize: 12,
                        color: isActive ? AppColors.success : Colors.grey,
                      ),
                    ),
                    value: isActive,
                    activeThumbColor: AppColors.success,
                    onChanged: (val) => setModalState(() => isActive = val),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 16),

                  AppButton(
                    text: 'حفظ التعديلات',
                    icon: Icons.save_rounded,
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('اسم القسم مطلوب'),
                            backgroundColor: AppColors.warning,
                          ),
                        );
                        return;
                      }

                      final updatedCat = CategoryEntity(
                        id: cat.id,
                        restaurantId: cat.restaurantId,
                        name: nameCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        imageUrl: currentImageUrl,
                        sortOrder: cat.sortOrder,
                        isActive: isActive,
                        createdAt: cat.createdAt,
                      );

                      context.read<CategoryCubit>().updateCategory(
                            updatedCat,
                            imageFile: selectedNewImage,
                          );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تحديث القسم بنجاح ✅'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── تأكيد الحذف ───
  void _confirmDeleteCategory(CategoryEntity cat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error),
            SizedBox(width: 8),
            Text('تأكيد الحذف', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'هل أنت متأكد من حذف قسم "${cat.name}"؟\nملاحظة: قد يؤثر حذف هذا القسم على الوجبات المرتبطة به.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              context.read<CategoryCubit>().deleteCategory(cat.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم حذف القسم بنجاح'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            child: const Text('حذف نهائي'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('إدارة فئات الوجبات', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 28),
            tooltip: 'إضافة قسم جديد',
            onPressed: _showAddCategoryDialog,
          ),
        ],
      ),
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, state) {
          if (state is CategoryLoading) {
            return const Center(child: LoadingIndicator(message: 'جاري تحميل الأقسام...'));
          }

          if (state is CategoryLoaded) {
            if (state.categories.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.category_outlined,
                      size: 64,
                      color: isDark ? Colors.white38 : Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'لا توجد فئات حالياً',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.white70 : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _showAddCategoryDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('إضافة أول قسم'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => context.read<CategoryCubit>().loadCategories(),
              color: AppColors.primary,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                itemCount: state.categories.length,
                itemBuilder: (context, index) {
                  final cat = state.categories[index];
                  return FadeInUp(
                    duration: Duration(milliseconds: 250 + (index * 60)),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // ─── صورة القسم أو أيقونة بديلة ───
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: AppColors.warmGradient,
                              ),
                              child: (cat.imageUrl != null && cat.imageUrl!.isNotEmpty)
                                  ? Image.network(
                                      cat.imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Center(
                                        child: Icon(Icons.restaurant_rounded,
                                            color: Colors.white, size: 28),
                                      ),
                                    )
                                  : const Center(
                                      child: Icon(Icons.restaurant_rounded,
                                          color: Colors.white, size: 28),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // ─── تفاصيل القسم ───
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        cat.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: cat.isActive
                                            ? AppColors.success.withValues(alpha: 0.12)
                                            : Colors.grey.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        cat.isActive ? 'مفعل' : 'معطل',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: cat.isActive
                                              ? AppColors.success
                                              : Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (cat.description != null &&
                                    cat.description!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    cat.description!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),

                          // ─── أزرار التعديل والحذف (CRUD) ───
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            tooltip: 'تعديل',
                            onPressed: () => _showEditCategoryDialog(cat),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded,
                                size: 20, color: AppColors.error),
                            tooltip: 'حذف',
                            onPressed: () => _confirmDeleteCategory(cat),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: AppButton(
            text: 'إضافة قسم جديد',
            icon: Icons.add_rounded,
            onPressed: _showAddCategoryDialog,
          ),
        ),
      ),
    );
  }
}
