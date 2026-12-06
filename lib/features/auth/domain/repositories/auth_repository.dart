import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

/// واجهة مستودع المصادقة في طبقة Domain
abstract class AuthRepository {
  /// تسجيل الدخول بالبريد الإلكتروني وكلمة المرور
  Future<Either<Failure, UserEntity>> loginWithEmail({
    required String email,
    required String password,
  });

  /// تسجيل الدخول بـ OTP
  Future<Either<Failure, void>> sendOtp({required String phone});

  /// التحقق من OTP
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String phone,
    required String otp,
  });

  /// تسجيل حساب جديد
  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
  });

  /// تسجيل الدخول بـ Google
  Future<Either<Failure, UserEntity>> loginWithGoogle();

  /// تسجيل الدخول بـ Apple
  Future<Either<Failure, UserEntity>> loginWithApple();

  /// الحصول على المستخدم الحالي
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// تسجيل الخروج
  Future<Either<Failure, void>> logout();

  /// تحديث بيانات المستخدم
  Future<Either<Failure, UserEntity>> updateProfile({
    String? fullName,
    String? phone,
    String? avatarUrl,
  });

  /// إعادة تعيين كلمة المرور
  Future<Either<Failure, void>> resetPassword({required String email});

  /// التحقق من حالة المصادقة
  bool get isAuthenticated;
}
