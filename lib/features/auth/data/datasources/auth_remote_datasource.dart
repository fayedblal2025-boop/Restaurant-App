import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../shared/enums/user_role.dart';
import '../models/user_model.dart';

/// واجهة مصدر بيانات المصادقة
abstract class AuthRemoteDataSource {
  Future<UserModel> loginWithEmail({
    required String email,
    required String password,
  });

  Future<void> sendOtp({required String phone});

  Future<UserModel> verifyOtp({
    required String phone,
    required String otp,
  });

  Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
  });

  Future<UserModel> loginWithGoogle();

  Future<UserModel> loginWithApple();

  Future<UserModel?> getCurrentUser();

  Future<void> logout();

  Future<UserModel> updateProfile({
    String? fullName,
    String? phone,
    String? avatarUrl,
  });

  Future<void> resetPassword({required String email});

  bool get isAuthenticated;
}

/// تنفيذ مصدر بيانات المصادقة باستخدام Supabase
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _client;

  AuthRemoteDataSourceImpl({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  @override
  Future<UserModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw const AppAuthException(message: 'Login failed');
      }

      return await _getOrCreateProfile(response.user!);
    } on AuthException catch (e) {
      throw AppAuthException(message: e.message);
    } catch (e) {
      if (e is AppAuthException) rethrow;
      final str = e.toString();
      if (str.contains('SocketException') ||
          str.contains('Failed host lookup') ||
          str.contains('HandshakeException')) {
        throw const NetworkException(
            message: 'تعذر الاتصال بالسيرفر. يرجى التأكد من اتصال الهاتف بالإنترنت.');
      }
      throw ServerException(message: str);
    }
  }

  @override
  Future<void> sendOtp({required String phone}) async {
    try {
      await _client.auth.signInWithOtp(phone: phone);
    } on AuthException catch (e) {
      throw AppAuthException(message: e.message);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        phone: phone,
        token: otp,
        type: OtpType.sms,
      );

      if (response.user == null) {
        throw const AppAuthException(message: 'OTP verification failed');
      }

      return await _getOrCreateProfile(response.user!);
    } on AuthException catch (e) {
      throw AppAuthException(message: e.message);
    } catch (e) {
      if (e is AppAuthException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'phone': phone,
          'role': role,
        },
      );

      if (response.user == null) {
        throw const AppAuthException(message: 'Registration failed');
      }

      // محاولة تحديث الملف الشخصي احتياطياً في حال كان هناك جلسة مفتوحة
      try {
        if (_client.auth.currentSession != null) {
          await _client.from('profiles').upsert({
            'id': response.user!.id,
            'email': email,
            'full_name': fullName,
            'phone': phone,
            'role': role,
            'updated_at': DateTime.now().toIso8601String(),
          });
        }
      } catch (_) {
        // المشغّل التلقائي (Database Trigger) في Supabase يقوم بإنشاء الملف تلقائياً
      }

      return UserModel(
        id: response.user!.id,
        email: email,
        phone: phone,
        fullName: fullName,
        role: _parseRole(role),
        createdAt: DateTime.now(),
      );
    } on AuthException catch (e) {
      throw AppAuthException(message: e.message);
    } catch (e) {
      if (e is AppAuthException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.restaurantapp://login-callback/',
      );

      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AppAuthException(message: 'Google login failed');
      }

      return await _getOrCreateProfile(user);
    } catch (e) {
      if (e is AppAuthException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> loginWithApple() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: 'io.supabase.restaurantapp://login-callback/',
      );

      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AppAuthException(message: 'Apple login failed');
      }

      return await _getOrCreateProfile(user);
    } catch (e) {
      if (e is AppAuthException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return null;

      final profileData =
          await _client.from('profiles').select().eq('id', user.id).single();

      return UserModel.fromJson(profileData);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> updateProfile({
    String? fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw const AppAuthException(message: 'User not authenticated');
      }

      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (fullName != null) updates['full_name'] = fullName;
      if (phone != null) updates['phone'] = phone;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      final response = await _client
          .from('profiles')
          .update(updates)
          .eq('id', userId)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      if (e is AppAuthException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> resetPassword({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw AppAuthException(message: e.message);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  bool get isAuthenticated => _client.auth.currentUser != null;

  // ─── Helper Methods ───

  Future<UserModel> _getOrCreateProfile(User user) async {
    try {
      final profileData =
          await _client.from('profiles').select().eq('id', user.id).single();

      return UserModel.fromJson(profileData);
    } catch (_) {
      // Profile doesn't exist, create one
      final newProfile = {
        'id': user.id,
        'email': user.email ?? '',
        'full_name': user.userMetadata?['full_name'] ?? user.email?.split('@').first ?? '',
        'phone': user.phone ?? user.userMetadata?['phone'],
        'role': user.userMetadata?['role'] ?? 'customer',
        'created_at': DateTime.now().toIso8601String(),
      };

      await _client.from('profiles').upsert(newProfile);
      return UserModel.fromJson(newProfile);
    }
  }

  UserRole _parseRole(String role) {
    return UserRole.fromString(role);
  }
}
