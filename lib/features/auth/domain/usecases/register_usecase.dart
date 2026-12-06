import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// معاملات التسجيل
class RegisterParams {
  final String email;
  final String password;
  final String fullName;
  final String phone;
  final String role;

  const RegisterParams({
    required this.email,
    required this.password,
    required this.fullName,
    required this.phone,
    required this.role,
  });
}

/// حالة استخدام تسجيل حساب جديد
class RegisterUseCase extends UseCase<UserEntity, RegisterParams> {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams params) {
    return _repository.register(
      email: params.email,
      password: params.password,
      fullName: params.fullName,
      phone: params.phone,
      role: params.role,
    );
  }
}
