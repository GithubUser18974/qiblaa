import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/providers/prayer_times_provider.dart';
import 'package:qibla/providers/settings_provider.dart';
import 'package:qibla/services/notification_service.dart';

/// Provider for NotificationService.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// A provider that listens to settings and prayer times changes to reschedule notifications.
/// Limits scheduling to 5 days to avoid Android AlarmManager limits (max 500).
final notificationSchedulerProvider = Provider<void>((ref) {
  final prayerState = ref.watch(prayerTimesProvider);
  final settings = ref.watch(settingsProvider);
  final notifService = ref.watch(notificationServiceProvider);

  if (prayerState.rollingDays.isNotEmpty) {
    // Debounce to prevent swamping AlarmManager during initialization/updates
    final timer = Timer(const Duration(milliseconds: 500), () async {
      final limitDays = prayerState.rollingDays.take(5).toList();

      try {
        if (settings.notificationsEnabled) {
          await notifService.schedulePrayerNotifications(
            limitDays,
            settings.prayerNotifications,
            prePrayerMinutes:
                settings.prePrayerMinutes > 0
                    ? settings.prePrayerMinutes
                    : null,
            selectedAdhan: settings.selectedAdhan,
            autoSilenceEnabled: settings.autoSilenceEnabled,
            autoSilenceDuration: settings.autoSilenceDuration,
          );
        } else {
          await notifService.cancelAll();
        }
      } catch (e) {
        // print('Error scheduling notifications: $e');
      }
    });

    ref.onDispose(() => timer.cancel());
  }
});
