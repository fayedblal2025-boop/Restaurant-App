import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_empty_state.dart';
import 'package:restaurant_app/core/widgets/app_error_widget.dart';
import 'package:restaurant_app/core/widgets/loading_indicator.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/menu_item_entity.dart';
import '../cubits/category_cubit.dart';
import '../cubits/category_state.dart';
import '../cubits/menu_cubit.dart';
import '../cubits/menu_state.dart';
import 'add_edit_menu_item_screen.dart';
import 'category_dialog.dart';

class RestaurantMenuScreen extends StatefulWidget {
  const RestaurantMenuScreen({super.key});

  @override
  State<RestaurantMenuScreen> createState() => _RestaurantMenuScreenState();
}

class _RestaurantMenuScreenState extends State<RestaurantMenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    context.read<CategoryCubit>().loadCategories();
    context.read<MenuCubit>().loadMenuItems();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCategoryDialog([CategoryEntity? category]) {
    showDialog(
      context: context,
      builder: (context) => CategoryDialog(categoryToEdit: category),
    );
  }

  void _openAddEditItemScreen([MenuItemEntity? item]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<CategoryCubit>()),
            BlocProvider.value(value: context.read<MenuCubit>()),
          ],
          child: AddEditMenuItemScreen(itemToEdit: item),
        ),
      ),
    );
  }

  void _confirmDelete(MenuItemEntity item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الوجبة'),
        content: Text('هل أنت متأكد من رغبتك في حذف "${item.name}" من القائمة نهائياً؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<MenuCubit>().deleteMenuItem(item.id);
            },
            child: const Text('حذف'),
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
        title: const Text(
          'إدارة القائمة والمخزون',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'إضافة فئة جديدة',
            icon: const Icon(Icons.create_new_folder_outlined),
            onPressed: () => _openCategoryDialog(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'إضافة وجبة',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        onPressed: () => _openAddEditItemScreen(),
      ),
      body: Column(
        children: [
          // ─── Search Bar ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (query) => context.read<MenuCubit>().search(query),
              decoration: InputDecoration(
                hintText: 'البحث عن وجبة أو مكوّن...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          context.read<MenuCubit>().search('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // ─── Category Tabs Bar ───
          BlocBuilder<CategoryCubit, CategoryState>(
            builder: (context, catState) {
              List<CategoryEntity> categories = [];
              if (catState is CategoryLoaded) {
                categories = catState.categories;
              }

              return SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // "All" chip
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilterChip(
                        label: const Text('الكل'),
                        selected: _selectedCategoryId == null,
                        selectedColor: AppColors.primary,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: _selectedCategoryId == null
                              ? Colors.white
                              : (isDark ? Colors.white70 : Colors.black87),
                          fontWeight: _selectedCategoryId == null
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedCategoryId = null);
                          context.read<MenuCubit>().filterByCategory(null);
                        },
                      ),
                    ),
                    // Category chips
                    ...categories.map((cat) {
                      final isSelected = _selectedCategoryId == cat.id;
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: GestureDetector(
                          onLongPress: () => _openCategoryDialog(cat),
                          child: FilterChip(
                            label: Text(cat.name),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            checkmarkColor: Colors.white,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (isDark ? Colors.white70 : Colors.black87),
                              fontWeight:
                                  isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (_) {
                              setState(() => _selectedCategoryId = cat.id);
                              context.read<MenuCubit>().filterByCategory(cat.id);
                            },
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),

          // ─── Menu Items List ───
          Expanded(
            child: BlocBuilder<MenuCubit, MenuState>(
              builder: (context, state) {
                if (state is MenuLoading) {
                  return const LoadingIndicator(message: 'جاري تحميل الوجبات...');
                }

                if (state is MenuError) {
                  return AppErrorWidget(
                    message: state.message,
                    onRetry: () => context.read<MenuCubit>().loadMenuItems(),
                  );
                }

                if (state is MenuLoaded) {
                  final items = state.filteredItems;

                  if (items.isEmpty) {
                    return AppEmptyState(
                      title: 'لا توجد وجبات في هذه القائمة',
                      subtitle: 'اضغط على زر "إضافة وجبة" لإنشاء صنف جديد الآن',
                      icon: Icons.restaurant_menu_rounded,
                      actionText: 'إضافة أول وجبة',
                      onAction: () => _openAddEditItemScreen(),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return FadeInUp(
                        duration: const Duration(milliseconds: 300),
                        delay: Duration(milliseconds: index * 40),
                        child: _MenuItemCard(
                          item: item,
                          onEdit: () => _openAddEditItemScreen(item),
                          onDelete: () => _confirmDelete(item),
                          onToggleAvailability: (val) {
                            context.read<MenuCubit>().toggleAvailability(item.id, val);
                          },
                        ),
                      );
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final MenuItemEntity item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleAvailability;

  const _MenuItemCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleAvailability,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Food Thumbnail ───
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                ),
                child: SizedBox(
                  width: 105,
                  height: 115,
                  child: item.imageUrl != null
                      ? Image.network(
                          item.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => _placeholderImage(),
                        )
                      : _placeholderImage(),
                ),
              ),
              const SizedBox(width: 12),

              // ─── Details ───
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (item.isFeatured)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              margin: const EdgeInsets.only(left: 8),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'مميز ⭐',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),

                      // ─── Badges (Prep Time, Calories) ───
                      Row(
                        children: [
                          if (item.calories != null) ...[
                            Icon(Icons.local_fire_department_outlined,
                                size: 14, color: AppColors.warning),
                            const SizedBox(width: 2),
                            Text(
                              '${item.calories} cal',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppColors.textHintDark
                                    : AppColors.textHintLight,
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Icon(Icons.schedule_rounded,
                              size: 14, color: AppColors.info),
                          const SizedBox(width: 2),
                          Text(
                            '${item.preparationTimeMinutes} د',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.textHintDark
                                  : AppColors.textHintLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Price ───
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.price.toStringAsFixed(2)} ر.س',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    if (item.discountedPrice != null)
                      Text(
                        '${item.discountedPrice!.toStringAsFixed(2)} ر.س',
                        style: TextStyle(
                          fontSize: 12,
                          decoration: TextDecoration.lineThrough,
                          color: isDark
                              ? AppColors.textHintDark
                              : AppColors.textHintLight,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(height: 1),

          // ─── Action Bar ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                // "نفذت الكمية" switch
                Switch(
                  value: item.isAvailable,
                  activeThumbColor: AppColors.primary,
                  onChanged: onToggleAvailability,
                ),
                Text(
                  item.isAvailable ? 'متوفر' : 'نفذت الكمية ⚠️',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: item.isAvailable ? AppColors.success : AppColors.error,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'تعديل',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: 'حذف',
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 20, color: AppColors.error),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholderImage() {
    return Container(
      color: AppColors.primary.withValues(alpha: 0.08),
      child: const Center(
        child: Icon(Icons.fastfood_rounded, size: 36, color: AppColors.primary),
      ),
    );
  }
}
