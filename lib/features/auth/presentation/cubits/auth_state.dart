import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

/// حالات المصادقة
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// الحالة الأولية
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// جاري التحميل
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// تم تسجيل الدخول بنجاح
class AuthAuthenticated extends AuthState {
  final UserEntity user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// لم يتم تسجيل الدخول
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// خطأ في المصادقة
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

/// تم إرسال OTP بنجاح
class AuthOtpSent extends AuthState {
  final String phone;

  const AuthOtpSent(this.phone);

  @override
  List<Object?> get props => [phone];
}

/// تم إرسال رابط إعادة تعيين كلمة المرور
class AuthPasswordResetSent extends AuthState {
  const AuthPasswordResetSent();
}

/// تم التسجيل بنجاح (يحتاج تأكيد البريد)
class AuthRegistered extends AuthState {
  final String email;

  const AuthRegistered(this.email);

  @override
  List<Object?> get props => [email];
}
