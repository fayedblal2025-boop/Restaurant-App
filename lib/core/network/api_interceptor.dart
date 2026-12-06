import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Interceptor للتعامل مع التوكنات وتجديدها تلقائياً
class ApiInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // إضافة التوكن للطلبات
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // تجديد التوكن عند انتهاء الصلاحية (401)
    if (err.response?.statusCode == 401) {
      try {
        final response = await Supabase.instance.client.auth.refreshSession();
        if (response.session != null) {
          // إعادة محاولة الطلب بالتوكن الجديد
          final options = err.requestOptions;
          options.headers['Authorization'] =
              'Bearer ${response.session!.accessToken}';

          final dio = Dio();
          final retryResponse = await dio.fetch(options);
          handler.resolve(retryResponse);
          return;
        }
      } catch (_) {
        // فشل تجديد التوكن - تسجيل الخروج
        await Supabase.instance.client.auth.signOut();
      }
    }
    handler.next(err);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    handler.next(response);
  }
}
