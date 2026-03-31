import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/services/qibla_service.dart';

/// Qibla stream provider — requires latitude & longitude.
final qiblaServiceProvider = Provider<QiblaService>((ref) {
  return QiblaService();
});

/// StreamProvider for continuous Qibla heading data.
final qiblaStreamProvider =
    StreamProvider.family<QiblaData, ({double lat, double lng})>((ref, coords) {
      final service = ref.watch(qiblaServiceProvider);
      return service.qiblaStream(coords.lat, coords.lng);
    });

/// Whether compass hardware is available.
final compassAvailableProvider = FutureProvider<bool>((ref) {
  return QiblaService.isCompassAvailable();
});
