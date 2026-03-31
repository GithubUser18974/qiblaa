import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/core/constants/app_constants.dart';
import 'package:qibla/providers/location_provider.dart';
import 'package:qibla/services/audio_manager_service.dart';
import 'package:qibla/services/storage_service.dart';

/// Settings state.
class SettingsState {
  final bool notificationsEnabled;
  final List<bool> prayerNotifications; // 6 toggles (one per prayer)
  final int prePrayerMinutes;
  final bool autoSilenceEnabled;
  final int autoSilenceDuration; // minutes
  final bool hasDndPermission;
  final String selectedAdhan;
  final bool isTestSilenceActive;
  final String themeMode;

  const SettingsState({
    this.notificationsEnabled = true,
    this.prayerNotifications = const [true, true, true, true, true, true],
    this.prePrayerMinutes = kDefaultPrePrayerMinutes,
    this.autoSilenceEnabled = false,
    this.autoSilenceDuration = kDefaultSilenceDuration,
    this.hasDndPermission = false,
    this.selectedAdhan = 'default',
    this.isTestSilenceActive = false,
    this.themeMode = 'dark',
  });

  SettingsState copyWith({
    bool? notificationsEnabled,
    List<bool>? prayerNotifications,
    int? prePrayerMinutes,
    bool? autoSilenceEnabled,
    int? autoSilenceDuration,
    bool? hasDndPermission,
    String? selectedAdhan,
    bool? isTestSilenceActive,
    String? themeMode,
  }) {
    return SettingsState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      prayerNotifications: prayerNotifications ?? this.prayerNotifications,
      prePrayerMinutes: prePrayerMinutes ?? this.prePrayerMinutes,
      autoSilenceEnabled: autoSilenceEnabled ?? this.autoSilenceEnabled,
      autoSilenceDuration: autoSilenceDuration ?? this.autoSilenceDuration,
      hasDndPermission: hasDndPermission ?? this.hasDndPermission,
      selectedAdhan: selectedAdhan ?? this.selectedAdhan,
      isTestSilenceActive: isTestSilenceActive ?? this.isTestSilenceActive,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

/// Settings notifier.
class SettingsNotifier extends StateNotifier<SettingsState> {
  final StorageService _storage;

  SettingsNotifier(this._storage) : super(const SettingsState()) {
    _loadSettings();
  }

  void _loadSettings() {
    state = SettingsState(
      notificationsEnabled: _storage.notificationsEnabled,
      prayerNotifications: List.generate(
        6,
        (i) => _storage.prayerNotifEnabled(i),
      ),
      prePrayerMinutes: _storage.prePrayerMinutes,
      autoSilenceEnabled: _storage.autoSilenceEnabled,
      autoSilenceDuration: _storage.autoSilenceDuration,
      selectedAdhan: _storage.selectedAdhan,
      themeMode: _storage.themeMode,
    );

    // Check DND permission on Android
    if (Platform.isAndroid) {
      _checkDnd();
    }
  }

  Future<void> _checkDnd() async {
    final hasDnd = await AudioManagerService.hasDndPermission();
    state = state.copyWith(hasDndPermission: hasDnd);
  }

  Future<void> setNotificationsEnabled(bool v) async {
    await _storage.setNotificationsEnabled(v);
    state = state.copyWith(notificationsEnabled: v);
  }

  Future<void> togglePrayerNotification(int index) async {
    final list = List<bool>.from(state.prayerNotifications);
    list[index] = !list[index];
    await _storage.setPrayerNotifEnabled(index, list[index]);
    state = state.copyWith(prayerNotifications: list);
  }

  Future<void> setPrePrayerMinutes(int v) async {
    await _storage.setPrePrayerMinutes(v);
    state = state.copyWith(prePrayerMinutes: v);
  }

  Future<void> setAutoSilenceEnabled(bool v) async {
    await _storage.setAutoSilenceEnabled(v);
    state = state.copyWith(autoSilenceEnabled: v);
  }

  Future<void> setAutoSilenceDuration(int minutes) async {
    await _storage.setAutoSilenceDuration(minutes);
    state = state.copyWith(autoSilenceDuration: minutes);
  }

  Future<void> setSelectedAdhan(String adhanId) async {
    await _storage.setSelectedAdhan(adhanId);
    state = state.copyWith(selectedAdhan: adhanId);
  }

  Future<void> setThemeMode(String mode) async {
    await _storage.setThemeMode(mode);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> openDndSettings() async {
    await AudioManagerService.openDndSettings();
  }

  Future<void> refreshDndPermission() async {
    await _checkDnd();
  }

  Future<void> toggleTestSilence() async {
    if (state.isTestSilenceActive) {
      final success = await AudioManagerService.restoreRingerMode();
      if (success) {
        state = state.copyWith(isTestSilenceActive: false);
      }
    } else {
      final success = await AudioManagerService.silenceDevice();
      if (success) {
        state = state.copyWith(isTestSilenceActive: true);
      }
    }
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) {
    return SettingsNotifier(ref.watch(storageProvider));
  },
);
