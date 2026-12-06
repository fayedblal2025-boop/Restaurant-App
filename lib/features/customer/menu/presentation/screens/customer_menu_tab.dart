import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_empty_state.dart';
import 'package:restaurant_app/core/widgets/app_error_widget.dart';
import 'package:restaurant_app/core/widgets/loading_indicator.dart';
import 'package:restaurant_app/features/restaurant/menu_management/domain/entities/category_entity.dart';
import 'package:restaurant_app/features/restaurant/menu_management/domain/entities/menu_item_entity.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/category_cubit.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/category_state.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/menu_cubit.dart';
import 'package:restaurant_app/features/restaurant/menu_management/presentation/cubits/menu_state.dart';
import 'package:restaurant_app/features/customer/menu/presentation/screens/item_details_sheet.dart';

class CustomerMenuTab extends StatefulWidget {
  const CustomerMenuTab({super.key});

  @override
  State<CustomerMenuTab> createState() => _CustomerMenuTabState();
}

class _CustomerMenuTabState extends State<CustomerMenuTab> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategoryId;
  String _selectedTag = 'الكل';

  final List<String> _filterTags = ['الكل', 'عروض خاصة 🔥', 'نباتي 🥗', 'حار 🌶️'];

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'قائمة الطعام الذكية',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // ─── Search Bar ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => context.read<MenuCubit>().search(val),
              decoration: InputDecoration(
                hintText: 'ابحث عن وجبة، مكون، أو نكهة...',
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
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // ─── Categories Horizontal List ───
          BlocBuilder<CategoryCubit, CategoryState>(
            builder: (context, catState) {
              List<CategoryEntity> categories = [];
              if (catState is CategoryLoaded) {
                categories = catState.categories;
              }

              final menuState = context.watch<MenuCubit>().state;
              final activeCatId = menuState is MenuLoaded ? menuState.activeCategoryId : _selectedCategoryId;

              return SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilterChip(
                        label: const Text('جميع الأصناف'),
                        selected: activeCatId == null,
                        selectedColor: AppColors.primary,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: activeCatId == null
                              ? Colors.white
                              : (isDark ? Colors.white70 : Colors.black87),
                          fontWeight: activeCatId == null
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedCategoryId = null);
                          context.read<MenuCubit>().filterByCategory(null);
                        },
                      ),
                    ),
                    ...categories.map((cat) {
                      final isSelected = activeCatId == cat.id;
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: FilterChip(
                          avatar: (cat.imageUrl != null && cat.imageUrl!.isNotEmpty)
                              ? CircleAvatar(
                                  backgroundImage: NetworkImage(cat.imageUrl!),
                                  backgroundColor: Colors.transparent,
                                )
                              : null,
                          label: Text(cat.name),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (isDark ? Colors.white70 : Colors.black87),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) {
                            setState(() => _selectedCategoryId = cat.id);
                            context.read<MenuCubit>().filterByCategory(cat.id);
                          },
                        ),
                      );
                    }),
                  ],
                ),
              );
            },
          ),

          // ─── Filter Tags (Offers, Veg, Spicy) ───
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filterTags.length,
              itemBuilder: (context, index) {
                final tag = _filterTags[index];
                final isSelected = _selectedTag == tag;
                return Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: ChoiceChip(
                    label: Text(tag, style: const TextStyle(fontSize: 12)),
                    selected: isSelected,
                    selectedColor: AppColors.secondary.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.secondary
                          : (isDark ? Colors.white60 : Colors.black54),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedTag = tag);
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),

          // ─── Dishes Grid / List ───
          Expanded(
            child: BlocBuilder<MenuCubit, MenuState>(
              builder: (context, state) {
                if (state is MenuLoading) {
                  return const LoadingIndicator(message: 'جاري تحميل قائمة الطعام...');
                }

                if (state is MenuError) {
                  return AppErrorWidget(
                    message: state.message,
                    onRetry: () => context.read<MenuCubit>().loadMenuItems(),
                  );
                }

                if (state is MenuLoaded) {
                  var items = state.filteredItems;

                  // Apply tag filter
                  if (_selectedTag == 'عروض خاصة 🔥') {
                    items = items.where((i) => i.discountedPrice != null).toList();
                  } else if (_selectedTag == 'نباتي 🥗') {
                    items = items.where((i) => i.tags.contains('vegetarian') || i.tags.contains('نباتي')).toList();
                  } else if (_selectedTag == 'حار 🌶️') {
                    items = items.where((i) => i.tags.contains('spicy') || i.tags.contains('حار')).toList();
                  }

                  if (items.isEmpty) {
                    return const AppEmptyState(
                      title: 'لا توجد وجبات تطابق بحثك',
                      subtitle: 'جرب البحث باسم آخر أو إزالة الفلاتر الحالية',
                      icon: Icons.search_off_rounded,
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      await Future.wait([
                        context.read<CategoryCubit>().loadCategories(),
                        context.read<MenuCubit>().loadMenuItems(),
                      ]);
                    },
                    child: GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return FadeInUp(
                          duration: const Duration(milliseconds: 300),
                          delay: Duration(milliseconds: (index % 6) * 40),
                          child: _CustomerItemCard(
                            item: item,
                            onTap: () => ItemDetailsSheet.show(context, item),
                          ),
                        );
                      },
                    ),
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

class _CustomerItemCard extends StatelessWidget {
  final MenuItemEntity item;
  final VoidCallback onTap;

  const _CustomerItemCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Image with Badges ───
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                  child: SizedBox(
                    width: double.infinity,
                    height: 120,
                    child: (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                        ? Image.network(
                            item.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _placeholder(),
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.grey.withValues(alpha: 0.1),
                                child: const Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                        : _placeholder(),
                  ),
                ),
                if (item.discountedPrice != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'خصم 🔥',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                if (!item.isAvailable)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(17)),
                      ),
                      child: const Center(
                        child: Text(
                          'نفذت الكمية',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // ─── Info ───
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.description,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textHintDark
                            : AppColors.textHintLight,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    // Price & Add button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${(item.discountedPrice ?? item.price).toStringAsFixed(2)} ر.س',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            if (item.discountedPrice != null)
                              Text(
                                '${item.price.toStringAsFixed(2)} ر.س',
                                style: TextStyle(
                                  fontSize: 10,
                                  decoration: TextDecoration.lineThrough,
                                  color: isDark
                                      ? AppColors.textHintDark
                                      : AppColors.textHintLight,
                                ),
                              ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.add, color: Colors.white, size: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.primary.withValues(alpha: 0.08),
      child: const Center(
        child: Icon(Icons.fastfood_rounded, color: AppColors.primary, size: 36),
      ),
    );
  }
}
