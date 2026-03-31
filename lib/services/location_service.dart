import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:qibla/core/utils/angle_utils.dart';

/// Handles location permission flow and coordinate fetching.
class LocationService {
  /// Check if location services are enabled.
  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  /// Request and verify permission level.
  /// Returns the final permission status.
  Future<LocationPermission> requestPermission() async {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    return perm;
  }

  /// Get current position with high accuracy.
  Future<Position> getCurrentPosition() async {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      ),
    );
  }

  /// Get last known position (fast, may be null).
  Future<Position?> getLastKnownPosition() => Geolocator.getLastKnownPosition();

  /// Reverse geocode to get a user-friendly location name.
  Future<String> getLocationName(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[
          if (p.locality != null && p.locality!.isNotEmpty) p.locality!,
          if (p.country != null && p.country!.isNotEmpty) p.country!,
        ];
        if (parts.isNotEmpty) return parts.join(', ');
      }
    } catch (_) {
      // Geocoding may fail offline — fallback to coords.
    }
    return '${lat.toStringAsFixed(2)}°, ${lng.toStringAsFixed(2)}°';
  }

  /// Check if user has moved more than [thresholdKm] from cached position.
  bool hasMovedSignificantly(
    double oldLat,
    double oldLng,
    double newLat,
    double newLng,
    double thresholdKm,
  ) {
    return AngleUtils.haversineKm(oldLat, oldLng, newLat, newLng) > thresholdKm;
  }
}
