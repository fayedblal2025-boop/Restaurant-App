import 'dart:math';
import 'package:flutter/foundation.dart';

/// نموذج بيانات الإحداثيات الجغرافية
class GeoPoint {
  final double latitude;
  final double longitude;

  const GeoPoint({required this.latitude, required this.longitude});
}

/// خدمة تحديد المواقع الجغرافية ومسافات التوصيل (GPS & Distance Calculator)
class LocationService {
  LocationService._();

  static final LocationService instance = LocationService._();

  /// الموقع الافتراضي (الرياض - شارع التحلية)
  static const GeoPoint defaultRestaurantLocation = GeoPoint(
    latitude: 24.7000,
    longitude: 46.6800,
  );

  /// جلب الموقع الجغرافي الحالي للمستخدم أو المندوب
  Future<GeoPoint?> getCurrentLocation() async {
    try {
      // إحداثيات موقع افتراضية متوافقة مع الخرائط
      return const GeoPoint(latitude: 24.7136, longitude: 46.6753);
    } catch (e) {
      debugPrint('[LocationService] تعذر جلب الموقع: $e');
      return defaultRestaurantLocation;
    }
  }

  /// حساب المسافة بين نقطتين بالكيلومتر باستخدام صيغة Haversine
  double calculateDistanceKm({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    const double earthRadiusKm = 6371.0;

    final double dLat = _degreesToRadians(endLatitude - startLatitude);
    final double dLon = _degreesToRadians(endLongitude - startLongitude);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(startLatitude)) *
            cos(_degreesToRadians(endLatitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return double.parse((earthRadiusKm * c).toStringAsFixed(2));
  }

  double _degreesToRadians(double degrees) {
    return degrees * (pi / 180.0);
  }
}
