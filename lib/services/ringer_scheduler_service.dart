import 'dart:io';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:qibla/services/audio_manager_service.dart';
import 'package:qibla/services/prayer_times_service.dart';

/// Manages scheduling of Android AlarmManager tasks to silence and restore the device ringer.
class RingerSchedulerService {
  static const int _silenceBaseId = 20000;
  static const int _restoreBaseId = 30000;

  /// Schedule auto-silence and restore for a list of days based on prayer times.
  static Future<void> scheduleForDays(
    List<DayPrayerTimes> days,
    int durationMinutes,
  ) async {
    if (!Platform.isAndroid) return;

    // Limit to 3 days for ringer scheduling to keep total alarms low
    final limitDays = days.length > 3 ? days.sublist(0, 3) : days;

    for (var d = 0; d < limitDays.length; d++) {
      final day = limitDays[d];
      for (var p = 0; p < 6; p++) {
        final prayerTime = day.all[p];
        if (prayerTime.isBefore(DateTime.now())) continue;

        // Unique ID per prayer across multiple days
        final silenceId = _silenceBaseId + (d * 10) + p;
        final restoreId = _restoreBaseId + (d * 10) + p;

        try {
          // Schedule Silence
          await AndroidAlarmManager.oneShotAt(
            prayerTime,
            silenceId,
            silenceAlarmEntryPoint,
            exact: true,
            wakeup: true,
            allowWhileIdle: true,
          );

          // Schedule Restore
          await AndroidAlarmManager.oneShotAt(
            prayerTime.add(Duration(minutes: durationMinutes)),
            restoreId,
            restoreAlarmEntryPoint,
            exact: true,
            wakeup: true,
            allowWhileIdle: true,
          );
        } catch (e) {
          // print('Error scheduling ringer alarm: $e');
        }
      }
    }
  }

  /// Cancels all scheduled ringer-related alarms.
  static Future<void> cancelAll() async {
    if (!Platform.isAndroid) return;
    for (var d = 0; d < 10; d++) {
      for (var p = 0; p < 6; p++) {
        await AndroidAlarmManager.cancel(_silenceBaseId + (d * 10) + p);
        await AndroidAlarmManager.cancel(_restoreBaseId + (d * 10) + p);
      }
    }
  }
}

/// Top-level or static entry point for silencing the device.
@pragma('vm:entry-point')
void silenceAlarmEntryPoint() {
  AudioManagerService.silenceDevice();
}

/// Top-level or static entry point for restoring the device ringer.
@pragma('vm:entry-point')
void restoreAlarmEntryPoint() {
  AudioManagerService.restoreRingerMode();
}
