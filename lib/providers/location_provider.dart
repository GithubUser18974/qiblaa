import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:qibla/services/location_service.dart';
import 'package:qibla/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences provider.
final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in main');
});

/// StorageService provider.
final storageProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(sharedPrefsProvider));
});

/// LocationService provider.
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

/// Location state.
class LocationState {
  final double? latitude;
  final double? longitude;
  final String? locationName;
  final bool isLoading;
  final String? error;
  final LocationPermission? permission;

  const LocationState({
    this.latitude,
    this.longitude,
    this.locationName,
    this.isLoading = false,
    this.error,
    this.permission,
  });

  bool get hasLocation => latitude != null && longitude != null;

  LocationState copyWith({
    double? latitude,
    double? longitude,
    String? locationName,
    bool? isLoading,
    String? error,
    LocationPermission? permission,
  }) {
    return LocationState(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationName: locationName ?? this.locationName,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      permission: permission ?? this.permission,
    );
  }
}

/// Location state notifier.
class LocationNotifier extends StateNotifier<LocationState> {
  final LocationService _service;
  final StorageService _storage;

  LocationNotifier(this._service, this._storage)
    : super(const LocationState()) {
    _loadCachedLocation();
  }

  void _loadCachedLocation() {
    final lat = _storage.latitude;
    final lng = _storage.longitude;
    final name = _storage.locationName;
    if (lat != null && lng != null) {
      state = state.copyWith(latitude: lat, longitude: lng, locationName: name);
    }
  }

  /// Request location with full permission flow.
  Future<void> requestLocation() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final serviceEnabled = await _service.isServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(
          isLoading: false,
          error: 'Location services are disabled',
        );
        return;
      }

      final permission = await _service.requestPermission();
      state = state.copyWith(permission: permission);

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          isLoading: false,
          error: 'Location permission denied',
        );
        return;
      }

      final position = await _service.getCurrentPosition();
      final name = await _service.getLocationName(
        position.latitude,
        position.longitude,
      );

      await _storage.saveLocation(position.latitude, position.longitude, name);

      state = state.copyWith(
        latitude: position.latitude,
        longitude: position.longitude,
        locationName: name,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Set manual coordinates.
  Future<void> setManualLocation(double lat, double lng) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final name = await _service.getLocationName(lat, lng);
      await _storage.saveLocation(lat, lng, name);
      state = state.copyWith(
        latitude: lat,
        longitude: lng,
        locationName: name,
        isLoading: false,
      );
    } catch (e) {
      await _storage.saveLocation(lat, lng, '$lat, $lng');
      state = state.copyWith(
        latitude: lat,
        longitude: lng,
        locationName: '$lat, $lng',
        isLoading: false,
      );
    }
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>(
  (ref) {
    return LocationNotifier(
      ref.watch(locationServiceProvider),
      ref.watch(storageProvider),
    );
  },
);
