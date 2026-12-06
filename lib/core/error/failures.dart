import 'package:equatable/equatable.dart';

/// الفئة الأساسية للأخطاء في التطبيق
abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure({required this.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

/// خطأ من الخادم
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

/// خطأ في الشبكة (لا يوجد اتصال)
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection'});
}

/// خطأ في التخزين المحلي
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache error'});
}

/// خطأ في المصادقة
class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

/// خطأ غير معروف
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.message = 'An unexpected error occurred'});
}

/// خطأ في صلاحيات المستخدم
class PermissionFailure extends Failure {
  const PermissionFailure({super.message = 'Permission denied'});
}

/// خطأ في التحقق من البيانات
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}
