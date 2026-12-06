/// ثوابت الـ API والخدمات السحابية
class ApiConstants {
  ApiConstants._();

  // ─── Supabase Configuration ───
  static const String supabaseUrl = 'https://bosdxuyfplshrymgjfkm.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJvc2R4dXlmcGxzaHJ5bWdqZmttIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODk3NTQ5NDcsImV4cCI6MjEwNTMzMDk0N30.RFGprF5CRFdl6YKWjE2c93xYkqKPv2t8hF9SMs7fB9Y';

  // ─── Storage Buckets ───
  static const String menuImagesBucket = 'menu-images';
  static const String avatarsBucket = 'avatars';
  static const String restaurantAssetsBucket = 'restaurant-assets';

  // ─── Networking & Timeouts ───
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  // ─── Pagination Defaults ───
  static const int defaultPageSize = 20;
}
