import 'package:equatable/equatable.dart';
import 'package:restaurant_app/features/auth/domain/entities/user_entity.dart';
import 'package:restaurant_app/shared/enums/user_role.dart';

abstract class AdminState extends Equatable {
  const AdminState();

  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {
  const AdminInitial();
}

class AdminLoading extends AdminState {
  const AdminLoading();
}

class AdminLoaded extends AdminState {
  final List<UserEntity> users;
  final UserRole? selectedRoleFilter;
  final String searchQuery;
  final Map<String, dynamic> settings;
  final Map<String, dynamic> stats;

  const AdminLoaded({
    required this.users,
    this.selectedRoleFilter,
    this.searchQuery = '',
    required this.settings,
    required this.stats,
  });

  List<UserEntity> get filteredUsers {
    return users.where((u) {
      final matchesRole =
          selectedRoleFilter == null || u.role == selectedRoleFilter;
      final matchesSearch = searchQuery.isEmpty ||
          u.fullName.toLowerCase().contains(searchQuery.toLowerCase()) ||
          u.email.toLowerCase().contains(searchQuery.toLowerCase()) ||
          (u.phone?.contains(searchQuery) ?? false);
      return matchesRole && matchesSearch;
    }).toList();
  }

  AdminLoaded copyWith({
    List<UserEntity>? users,
    UserRole? selectedRoleFilter,
    bool clearRoleFilter = false,
    String? searchQuery,
    Map<String, dynamic>? settings,
    Map<String, dynamic>? stats,
  }) {
    return AdminLoaded(
      users: users ?? this.users,
      selectedRoleFilter: clearRoleFilter
          ? null
          : (selectedRoleFilter ?? this.selectedRoleFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      settings: settings ?? this.settings,
      stats: stats ?? this.stats,
    );
  }

  @override
  List<Object?> get props => [
        users,
        selectedRoleFilter,
        searchQuery,
        settings,
        stats,
      ];
}

class AdminError extends AdminState {
  final String message;

  const AdminError({required this.message});

  @override
  List<Object?> get props => [message];
}
