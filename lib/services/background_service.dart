import 'package:qibla/core/constants/app_constants.dart';
import 'package:qibla/services/location_service.dart';
import 'package:qibla/services/notification_service.dart';
import 'package:qibla/services/prayer_times_service.dart';
import 'package:qibla/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

/// Background sync service using Workmanager.
class BackgroundService {
  /// Initialize Workmanager and register periodic task.
  static Future<void> initialize() async {
    await Workmanager().initialize(_callbackDispatcher);
  }

  /// Register periodic background sync (every 12 hours).
  static Future<void> registerPeriodicSync() async {
    await Workmanager().registerPeriodicTask(
      kBackgroundSyncTag,
      kBackgroundSyncTag,
      frequency: const Duration(hours: 12),
      constraints: Constraints(networkType: NetworkType.notRequired),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
    );
  }

  /// Cancel background sync.
  static Future<void> cancelSync() async {
    await Workmanager().cancelByTag(kBackgroundSyncTag);
  }
}

/// Top-level callback for Workmanager — must be a top-level function.
@pragma('vm:entry-point')
void _callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      if (task == kBackgroundSyncTag) {
        await _performBackgroundSync();
      }
      return true;
    } catch (e) {
      return false;
    }
  });
}

/// Perform the actual background sync work.
Future<void> _performBackgroundSync() async {
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  final locationService = LocationService();
  final prayerService = PrayerTimesService();
  final notifService = NotificationService();
  await notifService.initialize();

  // Try to get latest location
  double lat = storage.latitude ?? 0;
  double lng = storage.longitude ?? 0;

  try {
    final pos = await locationService.getCurrentPosition();
    if (storage.latitude != null &&
        locationService.hasMovedSignificantly(
          storage.latitude!,
          storage.longitude!,
          pos.latitude,
          pos.longitude,
          kSignificantChangeKm,
        )) {
      lat = pos.latitude;
      lng = pos.longitude;
      final name = await locationService.getLocationName(lat, lng);
      await storage.saveLocation(lat, lng, name);
    } else if (storage.latitude == null) {
      lat = pos.latitude;
      lng = pos.longitude;
      final name = await locationService.getLocationName(lat, lng);
      await storage.saveLocation(lat, lng, name);
    }
  } catch (_) {
    // Use cached location
  }

  if (lat == 0 && lng == 0) return;

  // Recalculate prayer times for next 7 days
  final method = CalcMethod.fromKey(storage.calculationMethod);
  final days = prayerService.generateRolling(lat, lng, method, days: 7);

  // Get notification preferences
  final enabledPrayers = List.generate(6, (i) => storage.prayerNotifEnabled(i));

  // Reschedule notifications
  if (storage.notificationsEnabled) {
    await notifService.schedulePrayerNotifications(
      days,
      enabledPrayers,
      prePrayerMinutes:
          storage.prePrayerMinutes > 0 ? storage.prePrayerMinutes : null,
      autoSilenceEnabled: storage.autoSilenceEnabled,
      autoSilenceDuration: storage.autoSilenceDuration,
    );
  }
}
