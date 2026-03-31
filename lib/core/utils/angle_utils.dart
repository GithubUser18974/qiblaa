import 'dart:math' as math;

import 'package:qibla/core/constants/app_constants.dart';

/// Utility functions for angle and bearing calculations.
class AngleUtils {
  AngleUtils._();

  /// Convert degrees to radians.
  static double toRadians(double degrees) => degrees * math.pi / 180.0;

  /// Convert radians to degrees.
  static double toDegrees(double radians) => radians * 180.0 / math.pi;

  /// Calculate the Qibla bearing from a given point to the Kaaba.
  /// Returns bearing in degrees from True North (0-360).
  static double qiblaBearing(double latitude, double longitude) {
    final lat1 = toRadians(latitude);
    final lng1 = toRadians(longitude);
    final lat2 = toRadians(kKaabaLatitude);
    final lng2 = toRadians(kKaabaLongitude);

    final dLng = lng2 - lng1;

    final y = math.sin(dLng) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);

    var bearing = toDegrees(math.atan2(y, x));
    return (bearing + 360) % 360;
  }

  /// Normalize angle to 0-360 range.
  static double normalize(double angle) => (angle % 360 + 360) % 360;

  /// Calculate shortest angular distance between two angles.
  static double shortestAngle(double from, double to) {
    var diff = normalize(to - from);
    if (diff > 180) diff -= 360;
    return diff;
  }

  /// Linear interpolate between two angles, handling wrap-around.
  static double lerpAngle(double from, double to, double t) {
    final diff = shortestAngle(from, to);
    return normalize(from + diff * t);
  }

  /// Haversine distance between two points in km.
  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const R = 6371.0; // Earth radius in km
    final dLat = toRadians(lat2 - lat1);
    final dLon = toRadians(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(toRadians(lat1)) *
            math.cos(toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return R * c;
  }
}
