import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:qibla/core/constants/app_constants.dart';
import 'package:qibla/services/audio_manager_service.dart';
import 'package:qibla/services/location_service.dart';
import 'package:qibla/services/notification_service.dart';
import 'package:qibla/services/prayer_times_service.dart';
import 'package:qibla/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PersistentBgService {
  static Future<void> initialize() async {
    if (!Platform.isAndroid) return;
    
    final service = FlutterBackgroundService();

    // Notification channel for the persistent background service itself
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'qibla_background_service',
      'Qibla Background Service',
      description: 'Keeps the app running in background for exact prayer alerts',
      importance: Importance.low,
    );

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    if (Platform.isAndroid) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: 'qibla_background_service',
        initialNotificationTitle: 'Qibla Background Service',
        initialNotificationContent: 'Monitoring prayer times',
        foregroundServiceNotificationId: 888,
        autoStartOnBoot: true,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }

  /// Start the background service. Call after the main UI is running.
  static Future<void> startService() async {
    if (!Platform.isAndroid) return;
    final service = FlutterBackgroundService();
    final isRunning = await service.isRunning();
    if (!isRunning) {
      await service.startService();
    }
  }
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  
  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });
    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
    service.on('stopService').listen((event) {
      service.stopSelf();
    });
  }

  // Reload preferences and check every 20 seconds
  Timer.periodic(const Duration(seconds: 20), (timer) async {
    try {
      if (service is AndroidServiceInstance) {
        if (await service.isForegroundService()) {
          // You could update notification content here if needed
        }
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final storage = StorageService(prefs);

      double lat = storage.latitude ?? 0;
      double lng = storage.longitude ?? 0;
      if (lat == 0 || lng == 0) return;

      final method = CalcMethod.fromKey(storage.calculationMethod);
      final prayerService = PrayerTimesService();
      
      // Get today's prayer times
      final days = prayerService.generateRolling(lat, lng, method, days: 1);
      if (days.isEmpty) return;
      
      final todayPrayers = days.first;
      final now = DateTime.now();
      
      // Last notification time to debounce (prevent multiple triggers in the same minute)
      final strLastNotified = prefs.getString('last_triggered_prayer_time');
      
      // Check for restoration of ringer
      final restoreTimeStr = prefs.getString('dnd_restore_time');
      if (restoreTimeStr != null) {
        final restoreTime = DateTime.parse(restoreTimeStr);
        if (now.isAfter(restoreTime)) {
          await AudioManagerService.restoreRingerMode();
          await prefs.remove('dnd_restore_time');
        }
      }
      
      for (int i = 0; i < 6; i++) {
        final pTime = todayPrayers.all[i];
        
        // Match exact minute
        if (pTime.year == now.year &&
            pTime.month == now.month &&
            pTime.day == now.day &&
            pTime.hour == now.hour &&
            pTime.minute == now.minute) {
              
          final pTimeIso = pTime.toIso8601String();
          if (strLastNotified == pTimeIso) continue; // Already handled
          
          await prefs.setString('last_triggered_prayer_time', pTimeIso);
          
          final isEnabled = storage.prayerNotifEnabled(i);
          if (isEnabled && storage.notificationsEnabled) {
             final notifService = NotificationService();
             await notifService.initialize();
             
             final selectedAdhan = 'default'; // Or get from preferences if you store it
             
             await notifService.showImmediateNotification(
               id: 2000 + i,
               title: '${kPrayerNames[i]} Prayer',
               body: 'It\'s time for ${kPrayerNames[i]} prayer',
               channelId: kPrayerChannelId,
               selectedAdhan: selectedAdhan,
             );
          }
          
          if (storage.autoSilenceEnabled) {
            final silenced = await AudioManagerService.silenceDevice();
            if (silenced) {
              final duration = storage.autoSilenceDuration;
              final rTime = now.add(Duration(minutes: duration));
              await prefs.setString('dnd_restore_time', rTime.toIso8601String());
            }
          }
          break;
        }
        
        // Pre-prayer checking
        final preMins = storage.prePrayerMinutes;
        if (preMins > 0) {
          final pTimeWarn = pTime.subtract(Duration(minutes: preMins));
          if (pTimeWarn.year == now.year &&
              pTimeWarn.month == now.month &&
              pTimeWarn.day == now.day &&
              pTimeWarn.hour == now.hour &&
              pTimeWarn.minute == now.minute) {
              
            final pTimeWarnIso = "WARN_" + pTime.toIso8601String();
            if (strLastNotified == pTimeWarnIso) continue; // Already handled
            
            await prefs.setString('last_triggered_prayer_time', pTimeWarnIso);
            
            final isEnabled = storage.prayerNotifEnabled(i);
            if (isEnabled && storage.notificationsEnabled) {
               final notifService = NotificationService();
               await notifService.initialize();
               await notifService.showImmediateNotification(
                 id: 3000 + i,
                 title: '${kPrayerNames[i]} in $preMins min',
                 body: '${kPrayerNames[i]} prayer is approaching',
                 channelId: kPrePrayerChannelId,
                 selectedAdhan: 'default',
               );
            }
          }
        }
      }
    } catch (e) {
       // Log error
    }
  });
}
