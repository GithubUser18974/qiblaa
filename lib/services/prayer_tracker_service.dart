import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum PrayerStatus { notYet, prayed, late, missed }

class PrayerTrackerService {
  final SharedPreferences _prefs;
  static const String _trackerKey = 'prayer_tracker_data';

  PrayerTrackerService(this._prefs);

  /// Returns a map of `DateString (yyyy-MM-dd) -> Map<PrayerIndex, PrayerStatus>`
  Map<String, Map<int, PrayerStatus>> loadTrackerData() {
    final raw = _prefs.getString(_trackerKey);
    if (raw == null) return {};

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, Map<int, PrayerStatus>>{};

      decoded.forEach((dateKey, dailyData) {
        final dailyMap = <int, PrayerStatus>{};
        (dailyData as Map<String, dynamic>).forEach((prayerKey, statusIndex) {
          final pIndex = int.tryParse(prayerKey);
          if (pIndex != null &&
              statusIndex is int &&
              statusIndex >= 0 &&
              statusIndex < PrayerStatus.values.length) {
            dailyMap[pIndex] = PrayerStatus.values[statusIndex];
          }
        });
        result[dateKey] = dailyMap;
      });

      return result;
    } catch (e) {
      return {};
    }
  }

  Future<void> saveTrackerData(Map<String, Map<int, PrayerStatus>> data) async {
    final encoded = <String, dynamic>{};

    data.forEach((dateKey, dailyMap) {
      final dailyEncoded = <String, int>{};
      dailyMap.forEach((prayerIndex, status) {
        dailyEncoded[prayerIndex.toString()] = status.index;
      });
      encoded[dateKey] = dailyEncoded;
    });

    await _prefs.setString(_trackerKey, jsonEncode(encoded));
  }
}
