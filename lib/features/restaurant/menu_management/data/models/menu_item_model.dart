import '../../domain/entities/menu_item_entity.dart';

class OptionChoiceModel extends OptionChoiceEntity {
  const OptionChoiceModel({
    required super.id,
    required super.name,
    super.priceDelta,
  });

  factory OptionChoiceModel.fromJson(Map<String, dynamic> json) {
    return OptionChoiceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      priceDelta: (json['price_delta'] as num?)?.toDouble() ?? 0.0,
    );
  }

  factory OptionChoiceModel.fromEntity(OptionChoiceEntity entity) {
    return OptionChoiceModel(
      id: entity.id,
      name: entity.name,
      priceDelta: entity.priceDelta,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price_delta': priceDelta,
    };
  }
}

class ItemOptionModel extends ItemOptionEntity {
  const ItemOptionModel({
    required super.id,
    required super.name,
    super.isRequired,
    required super.choices,
  });

  factory ItemOptionModel.fromJson(Map<String, dynamic> json) {
    return ItemOptionModel(
      id: json['id'] as String,
      name: json['name'] as String,
      isRequired: json['is_required'] as bool? ?? false,
      choices: (json['choices'] as List<dynamic>?)
              ?.map((c) => OptionChoiceModel.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  factory ItemOptionModel.fromEntity(ItemOptionEntity entity) {
    return ItemOptionModel(
      id: entity.id,
      name: entity.name,
      isRequired: entity.isRequired,
      choices: entity.choices,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'is_required': isRequired,
      'choices': choices
          .map((c) => OptionChoiceModel.fromEntity(c).toJson())
          .toList(),
    };
  }
}

class ItemAddonModel extends ItemAddonEntity {
  const ItemAddonModel({
    required super.id,
    required super.name,
    required super.price,
    super.maxQuantity,
  });

  factory ItemAddonModel.fromJson(Map<String, dynamic> json) {
    return ItemAddonModel(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      maxQuantity: (json['max_quantity'] as num?)?.toInt() ?? 5,
    );
  }

  factory ItemAddonModel.fromEntity(ItemAddonEntity entity) {
    return ItemAddonModel(
      id: entity.id,
      name: entity.name,
      price: entity.price,
      maxQuantity: entity.maxQuantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'max_quantity': maxQuantity,
    };
  }
}

class MenuItemModel extends MenuItemEntity {
  const MenuItemModel({
    required super.id,
    super.restaurantId,
    required super.categoryId,
    required super.name,
    required super.description,
    required super.price,
    super.discountedPrice,
    super.imageUrl,
    super.calories,
    super.preparationTimeMinutes,
    super.isAvailable,
    super.isFeatured,
    super.allergies,
    super.tags,
    super.options,
    super.addons,
    super.rating,
    super.reviewsCount,
    required super.createdAt,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'] as String,
      restaurantId: json['restaurant_id'] as String?,
      categoryId: json['category_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      discountedPrice: (json['discounted_price'] as num?)?.toDouble(),
      imageUrl: (json['image_url'] as String?)?.replaceAll('menu-images/menu-images/', 'menu-images/'),
      calories: (json['calories'] as num?)?.toInt(),
      preparationTimeMinutes:
          (json['preparation_time_minutes'] as num?)?.toInt() ?? 15,
      isAvailable: json['is_available'] as bool? ?? true,
      isFeatured: json['is_featured'] as bool? ?? false,
      allergies: (json['allergies'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => ItemOptionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      addons: (json['addons'] as List<dynamic>?)
              ?.map((e) => ItemAddonModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  factory MenuItemModel.fromEntity(MenuItemEntity entity) {
    return MenuItemModel(
      id: entity.id,
      restaurantId: entity.restaurantId,
      categoryId: entity.categoryId,
      name: entity.name,
      description: entity.description,
      price: entity.price,
      discountedPrice: entity.discountedPrice,
      imageUrl: entity.imageUrl,
      calories: entity.calories,
      preparationTimeMinutes: entity.preparationTimeMinutes,
      isAvailable: entity.isAvailable,
      isFeatured: entity.isFeatured,
      allergies: entity.allergies,
      tags: entity.tags,
      options: entity.options,
      addons: entity.addons,
      rating: entity.rating,
      reviewsCount: entity.reviewsCount,
      createdAt: entity.createdAt,
    );
  }

  Map<String, dynamic> toJson() => toDbJson();

  Map<String, dynamic> toDbJson({bool includeRelations = true}) {
    final map = <String, dynamic>{
      'id': id,
      if (restaurantId != null) 'restaurant_id': restaurantId,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'price': price,
      if (discountedPrice != null) 'discounted_price': discountedPrice,
      if (imageUrl != null) 'image_url': imageUrl,
      if (calories != null) 'calories': calories,
      'preparation_time_minutes': preparationTimeMinutes,
      'is_available': isAvailable,
      'is_featured': isFeatured,
      'allergies': allergies,
      'tags': tags,
      'rating': rating,
      'reviews_count': reviewsCount,
      'created_at': createdAt.toIso8601String(),
    };
    if (includeRelations) {
      map['options'] = options
          .map((o) => ItemOptionModel.fromEntity(o).toJson())
          .toList();
      map['addons'] = addons
          .map((a) => ItemAddonModel.fromEntity(a).toJson())
          .toList();
    }
    return map;
  }

  MenuItemModel copyWith({
    String? id,
    String? restaurantId,
    String? categoryId,
    String? name,
    String? description,
    double? price,
    double? discountedPrice,
    String? imageUrl,
    int? calories,
    int? preparationTimeMinutes,
    bool? isAvailable,
    bool? isFeatured,
    List<String>? allergies,
    List<String>? tags,
    List<ItemOptionEntity>? options,
    List<ItemAddonEntity>? addons,
    double? rating,
    int? reviewsCount,
    DateTime? createdAt,
  }) {
    return MenuItemModel(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      calories: calories ?? this.calories,
      preparationTimeMinutes:
          preparationTimeMinutes ?? this.preparationTimeMinutes,
      isAvailable: isAvailable ?? this.isAvailable,
      isFeatured: isFeatured ?? this.isFeatured,
      allergies: allergies ?? this.allergies,
      tags: tags ?? this.tags,
      options: options ?? this.options,
      addons: addons ?? this.addons,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
