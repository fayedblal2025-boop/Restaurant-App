import 'package:equatable/equatable.dart';

class OptionChoiceEntity extends Equatable {
  final String id;
  final String name;
  final double priceDelta;

  const OptionChoiceEntity({
    required this.id,
    required this.name,
    this.priceDelta = 0.0,
  });

  @override
  List<Object?> get props => [id, name, priceDelta];
}

class ItemOptionEntity extends Equatable {
  final String id;
  final String name;
  final bool isRequired;
  final List<OptionChoiceEntity> choices;

  const ItemOptionEntity({
    required this.id,
    required this.name,
    this.isRequired = false,
    required this.choices,
  });

  @override
  List<Object?> get props => [id, name, isRequired, choices];
}

class ItemAddonEntity extends Equatable {
  final String id;
  final String name;
  final double price;
  final int maxQuantity;

  const ItemAddonEntity({
    required this.id,
    required this.name,
    required this.price,
    this.maxQuantity = 5,
  });

  @override
  List<Object?> get props => [id, name, price, maxQuantity];
}

class MenuItemEntity extends Equatable {
  final String id;
  final String? restaurantId;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final double? discountedPrice;
  final String? imageUrl;
  final int? calories;
  final int preparationTimeMinutes;
  final bool isAvailable;
  final bool isFeatured;
  final List<String> allergies;
  final List<String> tags;
  final List<ItemOptionEntity> options;
  final List<ItemAddonEntity> addons;
  final double rating;
  final int reviewsCount;
  final DateTime createdAt;

  const MenuItemEntity({
    required this.id,
    this.restaurantId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.discountedPrice,
    this.imageUrl,
    this.calories,
    this.preparationTimeMinutes = 15,
    this.isAvailable = true,
    this.isFeatured = false,
    this.allergies = const [],
    this.tags = const [],
    this.options = const [],
    this.addons = const [],
    this.rating = 5.0,
    this.reviewsCount = 0,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        restaurantId,
        categoryId,
        name,
        description,
        price,
        discountedPrice,
        imageUrl,
        calories,
        preparationTimeMinutes,
        isAvailable,
        isFeatured,
        allergies,
        tags,
        options,
        addons,
        rating,
        reviewsCount,
        createdAt,
      ];
}
