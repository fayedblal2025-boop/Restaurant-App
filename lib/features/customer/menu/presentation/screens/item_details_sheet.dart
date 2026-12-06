import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'package:restaurant_app/config/themes/app_colors.dart';
import 'package:restaurant_app/core/widgets/app_button.dart';
import 'package:restaurant_app/core/widgets/app_text_field.dart';
import 'package:restaurant_app/features/restaurant/menu_management/domain/entities/menu_item_entity.dart';
import 'package:restaurant_app/features/customer/cart/domain/entities/cart_item_entity.dart';
import 'package:restaurant_app/features/customer/cart/presentation/cubits/cart_cubit.dart';

class ItemDetailsSheet extends StatefulWidget {
  final MenuItemEntity item;

  const ItemDetailsSheet({super.key, required this.item});

  static Future<void> show(BuildContext context, MenuItemEntity item) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<CartCubit>(),
        child: ItemDetailsSheet(item: item),
      ),
    );
  }

  @override
  State<ItemDetailsSheet> createState() => _ItemDetailsSheetState();
}

class _ItemDetailsSheetState extends State<ItemDetailsSheet> {
  int _quantity = 1;
  OptionChoiceEntity? _selectedOption;
  final Set<ItemAddonEntity> _selectedAddons = {};
  final TextEditingController _instructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.item.options.isNotEmpty && widget.item.options.first.choices.isNotEmpty) {
      _selectedOption = widget.item.options.first.choices.first;
    }
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  double get _currentUnitPrice {
    final basePrice = widget.item.discountedPrice ?? widget.item.price;
    final optionDelta = _selectedOption?.priceDelta ?? 0.0;
    final addonsTotal = _selectedAddons.fold<double>(
      0.0,
      (sum, addon) => sum + addon.price,
    );
    return basePrice + optionDelta + addonsTotal;
  }

  double get _totalPrice => _currentUnitPrice * _quantity;

  void _addToCart() {
    final cartItem = CartItemEntity(
      id: const Uuid().v4(),
      menuItem: widget.item,
      selectedOption: _selectedOption,
      selectedAddons: _selectedAddons.toList(),
      specialInstructions: _instructionsController.text.trim().isNotEmpty
          ? _instructionsController.text.trim()
          : null,
      quantity: _quantity,
    );

    context.read<CartCubit>().addItem(cartItem);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت إضافة "${widget.item.name}" إلى السلة 🛒'),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // ─── Header Image with close button ───
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: SizedBox(
                  width: double.infinity,
                  height: 220,
                  child: widget.item.imageUrl != null
                      ? Image.network(
                          widget.item.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => _placeholderHeader(),
                        )
                      : _placeholderHeader(),
                ),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: CircleAvatar(
                  backgroundColor: Colors.black45,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ],
          ),

          // ─── Content Scrollable ───
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Title & Base Price ───
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.item.name,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${(widget.item.discountedPrice ?? widget.item.price).toStringAsFixed(2)} ر.س',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          if (widget.item.discountedPrice != null)
                            Text(
                              '${widget.item.price.toStringAsFixed(2)} ر.س',
                              style: TextStyle(
                                fontSize: 13,
                                decoration: TextDecoration.lineThrough,
                                color: isDark
                                    ? AppColors.textHintDark
                                    : AppColors.textHintLight,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),

                  // ─── Prep time & Calories ───
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (widget.item.calories != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_fire_department,
                                  size: 14, color: AppColors.warning),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.item.calories} سعرة حرارية',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.schedule, size: 14, color: AppColors.info),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.item.preparationTimeMinutes} دقيقة تحضير',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.info,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // ─── Description ───
                  const SizedBox(height: 14),
                  Text(
                    widget.item.description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),

                  // ─── Allergens warning ───
                  if (widget.item.allergies.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 16, color: AppColors.warning),
                        const SizedBox(width: 6),
                        Text(
                          'يحتوي على: ${widget.item.allergies.join("، ")}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ],

                  // ─── Options Selector (e.g. Size) ───
                  if (widget.item.options.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'اختر الحجم / النوع',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.item.options.expand((option) => option.choices).map((choice) {
                      final isSelected = _selectedOption?.id == choice.id;
                      return InkWell(
                        onTap: () => setState(() => _selectedOption = choice),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary.withValues(alpha: 0.08)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : (isDark ? AppColors.borderDark : AppColors.borderLight),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                                color: isSelected ? AppColors.primary : (isDark ? AppColors.textHintDark : AppColors.textHintLight),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  choice.name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                  ),
                                ),
                              ),
                              if (choice.priceDelta > 0)
                                Text(
                                  '+${choice.priceDelta.toStringAsFixed(2)} ر.س',
                                  style: const TextStyle(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],

                  // ─── Addons Selector ───
                  if (widget.item.addons.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'إضافات اختيارية',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.item.addons.map((addon) {
                      final isChecked = _selectedAddons.contains(addon);
                      return CheckboxListTile(
                        value: isChecked,
                        activeColor: AppColors.primary,
                        title: Text(addon.name),
                        secondary: Text(
                          '+${addon.price.toStringAsFixed(2)} ر.س',
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedAddons.add(addon);
                            } else {
                              _selectedAddons.remove(addon);
                            }
                          });
                        },
                      );
                    }),
                  ],

                  // ─── Special Instructions ───
                  const SizedBox(height: 20),
                  Text(
                    'ملاحظات خاصة للمطبخ',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 6),
                  AppTextField(
                    controller: _instructionsController,
                    hint: 'مثال: بدون بصل، صوص إضافي على جنب...',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // ─── Bottom Sticky Action Bar ───
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Quantity Counter
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : AppColors.inputFillLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 18),
                          onPressed: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                        ),
                        Text(
                          '$_quantity',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, size: 18),
                          onPressed: () => setState(() => _quantity++),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Add to Cart Button
                  Expanded(
                    child: AppButton(
                      text: 'إضافة ${_totalPrice.toStringAsFixed(2)} ر.س',
                      icon: Icons.shopping_bag_outlined,
                      onPressed: widget.item.isAvailable ? _addToCart : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholderHeader() {
    return Container(
      color: AppColors.primary.withValues(alpha: 0.1),
      child: const Center(
        child: Icon(Icons.restaurant_menu_rounded, size: 64, color: AppColors.primary),
      ),
    );
  }
}
