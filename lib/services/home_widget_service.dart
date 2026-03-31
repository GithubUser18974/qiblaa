import 'package:home_widget/home_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/core/constants/app_constants.dart';
import 'package:qibla/providers/prayer_times_provider.dart';
import 'dart:io';

class HomeWidgetService {
  static const String appGroupId = 'group.com.onelinkwallet.qibla'; // iOS App Group
  static const String androidWidgetName = 'PrayerWidgetProvider'; // Android Receiver

  static Future<void> initialize() async {
    await HomeWidget.setAppGroupId(appGroupId);
  }

  static Future<void> updateWidgetData(PrayerTimesState state) async {
    if (state.today == null || state.nextPrayerIndex < 0) return;

    final nextName = kPrayerNames[state.nextPrayerIndex];
    final nextTime = state.today!.formattedTime(state.nextPrayerIndex);
    
    // Save data to be picked up by native side
    await HomeWidget.saveWidgetData<String>('prayer_name', nextName);
    await HomeWidget.saveWidgetData<String>('prayer_time', nextTime);
    
    // Convert remaining duration to milliseconds timestamp for native chronometer
    final nextDateTime = state.today!.all[state.nextPrayerIndex];
    await HomeWidget.saveWidgetData<int>('prayer_timestamp', nextDateTime.millisecondsSinceEpoch);

    // Trigger widget update
    await HomeWidget.updateWidget(
      name: androidWidgetName,
      iOSName: 'PrayerWidget',
    );
  }
}

// Provider instance to be watched/triggered from the main app lifecycle
final homeWidgetProvider = Provider<HomeWidgetService>((ref) {
  return HomeWidgetService();
});
