import 'dart:io';

import 'package:hijri/hijri_calendar.dart';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/app.dart';
import 'package:qibla/providers/location_provider.dart';
import 'package:qibla/providers/prayer_tracker_provider.dart';
import 'package:qibla/providers/tasbeeh_provider.dart';
import 'package:qibla/services/background_service.dart';
import 'package:qibla/services/notification_service.dart';
import 'package:qibla/services/prayer_tracker_service.dart';
import 'package:qibla/services/qaza_service.dart';
import 'package:qibla/providers/qaza_provider.dart';
import 'package:qibla/services/storage_service.dart';
import 'package:qibla/services/home_widget_service.dart';
import 'package:qibla/services/persistent_bg_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hijri global locale before UI maps it
  HijriCalendar.setLocal('en');

  // System UI
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF1A1A2E),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Lock portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize services
  final prefs = await SharedPreferences.getInstance();
  final notifService = NotificationService();
  await notifService.initialize();
  
  await PersistentBgService.initialize();

  // Keep workmanager as fallback, but foreground service handles actual exact times now
  await BackgroundService.initialize();
  await BackgroundService.registerPeriodicSync();

  if (Platform.isAndroid) {
    await AndroidAlarmManager.initialize();
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        storageServiceProvider.overrideWithValue(StorageService(prefs)),
        qazaServiceProvider.overrideWithValue(QazaService(prefs)),
        prayerTrackerServiceProvider.overrideWithValue(
          PrayerTrackerService(prefs),
        ),
      ],
      child: const QiblaApp(),
    ),
  );

  // Initialize native widget groups
  await HomeWidgetService.initialize();

  // Start the background service AFTER the main engine is fully initialized
  // to prevent multi-engine geolocator conflicts.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    PersistentBgService.startService();
  });
}
