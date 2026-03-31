import 'dart:convert';

import 'package:qibla/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around SharedPreferences for typed access.
class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  // ─── Location ───
  double? get latitude => _prefs.getDouble(PrefKeys.latitude);
  double? get longitude => _prefs.getDouble(PrefKeys.longitude);
  String? get locationName => _prefs.getString(PrefKeys.locationName);

  Future<void> saveLocation(double lat, double lng, String name) async {
    await _prefs.setDouble(PrefKeys.latitude, lat);
    await _prefs.setDouble(PrefKeys.longitude, lng);
    await _prefs.setString(PrefKeys.locationName, name);
  }

  // ─── Calculation method ───
  String get calculationMethod =>
      _prefs.getString(PrefKeys.calculationMethod) ?? 'egyptian';

  Future<void> setCalculationMethod(String method) =>
      _prefs.setString(PrefKeys.calculationMethod, method);

  // ─── Notifications ───
  bool get notificationsEnabled =>
      _prefs.getBool(PrefKeys.notificationsEnabled) ?? true;

  Future<void> setNotificationsEnabled(bool v) =>
      _prefs.setBool(PrefKeys.notificationsEnabled, v);

  // ─── Theme ───
  String get themeMode => _prefs.getString(PrefKeys.themeMode) ?? 'dark';

  Future<void> setThemeMode(String mode) =>
      _prefs.setString(PrefKeys.themeMode, mode);

  // ─── Custom Adhan ───
  String get selectedAdhan =>
      _prefs.getString(PrefKeys.selectedAdhan) ?? 'default';

  Future<void> setSelectedAdhan(String id) =>
      _prefs.setString(PrefKeys.selectedAdhan, id);

  bool prayerNotifEnabled(int index) {
    final keys = [
      PrefKeys.notifFajr,
      PrefKeys.notifSunrise,
      PrefKeys.notifDhuhr,
      PrefKeys.notifAsr,
      PrefKeys.notifMaghrib,
      PrefKeys.notifIsha,
    ];
    return _prefs.getBool(keys[index]) ?? true;
  }

  Future<void> setPrayerNotifEnabled(int index, bool val) {
    final keys = [
      PrefKeys.notifFajr,
      PrefKeys.notifSunrise,
      PrefKeys.notifDhuhr,
      PrefKeys.notifAsr,
      PrefKeys.notifMaghrib,
      PrefKeys.notifIsha,
    ];
    return _prefs.setBool(keys[index], val);
  }

  int get prePrayerMinutes =>
      _prefs.getInt(PrefKeys.prePrayerMinutes) ?? kDefaultPrePrayerMinutes;

  Future<void> setPrePrayerMinutes(int v) =>
      _prefs.setInt(PrefKeys.prePrayerMinutes, v);

  // ─── Auto Silence ───
  bool get autoSilenceEnabled =>
      _prefs.getBool(PrefKeys.autoSilenceEnabled) ?? false;

  Future<void> setAutoSilenceEnabled(bool v) =>
      _prefs.setBool(PrefKeys.autoSilenceEnabled, v);

  int get autoSilenceDuration =>
      _prefs.getInt(PrefKeys.autoSilenceDuration) ?? kDefaultSilenceDuration;

  Future<void> setAutoSilenceDuration(int v) =>
      _prefs.setInt(PrefKeys.autoSilenceDuration, v);

  // ─── Onboarding ───
  bool get onboardingComplete =>
      _prefs.getBool(PrefKeys.onboardingComplete) ?? false;

  Future<void> setOnboardingComplete(bool v) =>
      _prefs.setBool(PrefKeys.onboardingComplete, v);

  // ─── Cached Prayer Times ───
  Future<void> cachePrayerTimes(Map<String, dynamic> data) =>
      _prefs.setString(PrefKeys.cachedPrayerTimes, jsonEncode(data));

  Map<String, dynamic>? get cachedPrayerTimes {
    final raw = _prefs.getString(PrefKeys.cachedPrayerTimes);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  // ─── Tasbeeh ───
  int get tasbeehCount => _prefs.getInt(PrefKeys.tasbeehCount) ?? 0;
  Future<void> setTasbeehCount(int v) =>
      _prefs.setInt(PrefKeys.tasbeehCount, v);

  int get tasbeehGoal => _prefs.getInt(PrefKeys.tasbeehGoal) ?? 33;
  Future<void> setTasbeehGoal(int v) => _prefs.setInt(PrefKeys.tasbeehGoal, v);

  String get tasbeehDhikrId =>
      _prefs.getString(PrefKeys.tasbeehDhikrId) ?? 'subhanallah';
  Future<void> setTasbeehDhikrId(String v) =>
      _prefs.setString(PrefKeys.tasbeehDhikrId, v);
}
