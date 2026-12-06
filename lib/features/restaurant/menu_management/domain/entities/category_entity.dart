import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String? restaurantId;
  final String name;
  final String? description;
  final String? imageUrl;
  final int sortOrder;
  final bool isActive;
  final DateTime createdAt;

  const CategoryEntity({
    required this.id,
    this.restaurantId,
    required this.name,
    this.description,
    this.imageUrl,
    this.sortOrder = 0,
    this.isActive = true,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        restaurantId,
        name,
        description,
        imageUrl,
        sortOrder,
        isActive,
        createdAt,
      ];
}
