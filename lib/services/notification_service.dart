import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:qibla/core/constants/app_constants.dart';
import 'package:qibla/services/prayer_times_service.dart';
import 'package:qibla/services/ringer_scheduler_service.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Manages local notification scheduling for prayer times.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Initialize the notification system.
  Future<void> initialize({String selectedAdhan = 'default'}) async {
    if (_initialized) return;
    tzdata.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    // Create Android notification channels
    if (Platform.isAndroid) {
      final androidPlugin =
          _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      // Prayer channel (high importance, custom sound if set)
      await androidPlugin?.createNotificationChannel(
        AndroidNotificationChannel(
          kPrayerChannelId,
          kPrayerChannelName,
          description: kPrayerChannelDesc,
          importance: Importance.high,
          playSound: true,
          sound:
              selectedAdhan == 'default'
                  ? null
                  : RawResourceAndroidNotificationSound(selectedAdhan),
        ),
      );

      // Pre-prayer channel (default importance, default sound)
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          kPrePrayerChannelId,
          kPrePrayerChannelName,
          description: kPrePrayerChannelDesc,
          importance: Importance.defaultImportance,
        ),
      );
    }

    _initialized = true;
  }

  /// Request notification permission (iOS 15+, Android 13+).
  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final android =
          _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      return await android?.requestNotificationsPermission() ?? false;
    } else {
      final ios =
          _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
  }

  /// Schedule prayer notifications for a list of days.
  Future<void> schedulePrayerNotifications(
    List<DayPrayerTimes> days,
    List<bool> enabledPrayers, {
    int? prePrayerMinutes,
    String selectedAdhan = 'default',
    bool autoSilenceEnabled = false,
    int autoSilenceDuration = 15,
  }) async {
    await _plugin.cancelAll();

    if (Platform.isAndroid) {
      // Foreground service handles auto-silence in real-time now
      // RingerSchedulerService.scheduleForDays and cancelAll are no longer needed
      // because exact alarms are unreliable for this anyway.
    }

    int notifId = 1000;
    for (final day in days) {
      for (var i = 0; i < day.all.length; i++) {
        if (!enabledPrayers[i]) continue;

        final prayerTime = day.all[i];
        if (prayerTime.isBefore(DateTime.now())) continue;

        await _scheduleNotification(
          id: notifId++,
          title: '${kPrayerNames[i]} Prayer',
          body: 'It\'s time for ${kPrayerNames[i]} prayer',
          dateTime: prayerTime,
          channelId: kPrayerChannelId,
          selectedAdhan: selectedAdhan,
        );

        if (prePrayerMinutes != null && prePrayerMinutes > 0) {
          final warningTime = prayerTime.subtract(
            Duration(minutes: prePrayerMinutes),
          );
          if (warningTime.isAfter(DateTime.now())) {
            await _scheduleNotification(
              id: notifId++,
              title: '${kPrayerNames[i]} in $prePrayerMinutes min',
              body: '${kPrayerNames[i]} prayer is approaching',
              dateTime: warningTime,
              channelId: kPrePrayerChannelId,
              selectedAdhan: 'default',
            );
          }
        }
      }
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
    required String channelId,
    required String selectedAdhan,
  }) async {
    final tzDateTime = tz.TZDateTime.from(dateTime, tz.local);

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzDateTime,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelId == kPrayerChannelId
                ? kPrayerChannelName
                : kPrePrayerChannelName,
            channelDescription:
                channelId == kPrayerChannelId
                    ? kPrayerChannelDesc
                    : kPrePrayerChannelDesc,
            importance:
                channelId == kPrayerChannelId
                    ? Importance.high
                    : Importance.defaultImportance,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
            sound:
                selectedAdhan == 'default'
                    ? null
                    : RawResourceAndroidNotificationSound(selectedAdhan),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (e) {
      // print('Error scheduling notification alarm: $e');
    }
  }

  /// Cancel all notifications.
  Future<void> cancelAll() => _plugin.cancelAll();

  /// Show an immediate notification (used by foreground service precise alerts)
  Future<void> showImmediateNotification({
    required int id,
    required String title,
    required String body,
    required String channelId,
    required String selectedAdhan,
  }) async {
    try {
      await _plugin.show(
         id:  DateTime.now().millisecondsSinceEpoch.remainder(100000),
       title:  title,
        body:  body,
         notificationDetails:
        NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelId == kPrayerChannelId
                ? kPrayerChannelName
                : kPrePrayerChannelName,
            channelDescription:
                channelId == kPrayerChannelId
                    ? kPrayerChannelDesc
                    : kPrePrayerChannelDesc,
            importance:
                channelId == kPrayerChannelId
                    ? Importance.high
                    : Importance.defaultImportance,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
            sound:
                selectedAdhan == 'default'
                    ? null
                    : RawResourceAndroidNotificationSound(selectedAdhan),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    } catch (e) {
      // Ignored
    }
  }
}
