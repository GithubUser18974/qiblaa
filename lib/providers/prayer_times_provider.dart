import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/providers/location_provider.dart';
import 'package:qibla/services/prayer_times_service.dart';
import 'package:qibla/services/storage_service.dart';
import 'package:qibla/services/home_widget_service.dart';

/// PrayerTimesService provider.
final prayerTimesServiceProvider = Provider<PrayerTimesService>((ref) {
  return PrayerTimesService();
});

/// Prayer times state.
class PrayerTimesState {
  final DayPrayerTimes? today;
  final List<DayPrayerTimes> rollingDays;
  final CalcMethod method;
  final int nextPrayerIndex;
  final Duration? timeUntilNext;
  final bool isLoading;

  const PrayerTimesState({
    this.today,
    this.rollingDays = const [],
    this.method = CalcMethod.egyptian,
    this.nextPrayerIndex = -1,
    this.timeUntilNext,
    this.isLoading = false,
  });

  PrayerTimesState copyWith({
    DayPrayerTimes? today,
    List<DayPrayerTimes>? rollingDays,
    CalcMethod? method,
    int? nextPrayerIndex,
    Duration? timeUntilNext,
    bool? isLoading,
  }) {
    return PrayerTimesState(
      today: today ?? this.today,
      rollingDays: rollingDays ?? this.rollingDays,
      method: method ?? this.method,
      nextPrayerIndex: nextPrayerIndex ?? this.nextPrayerIndex,
      timeUntilNext: timeUntilNext ?? this.timeUntilNext,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Prayer times state notifier.
class PrayerTimesNotifier extends StateNotifier<PrayerTimesState> {
  final PrayerTimesService _service;
  final StorageService _storage;

  PrayerTimesNotifier(this._service, this._storage, Ref ref)
    : super(const PrayerTimesState()) {
    // Load saved calculation method
    final savedMethod = CalcMethod.fromKey(_storage.calculationMethod);
    state = state.copyWith(method: savedMethod);
  }

  /// Calculate prayer times for current location.
  void calculate(double latitude, double longitude) {
    state = state.copyWith(isLoading: true);

    final now = DateTime.now();
    final today = _service.calculateForDay(
      latitude,
      longitude,
      now,
      state.method,
    );
    final rolling = _service.generateRolling(latitude, longitude, state.method);
    final nextIdx = today.nextPrayerIndex(now);
    final timeUntil = today.timeUntilNext(now);

    state = state.copyWith(
      today: today,
      rollingDays: rolling,
      nextPrayerIndex: nextIdx,
      timeUntilNext: timeUntil,
      isLoading: false,
    );

    // Update native iOS/Android home widgets
    HomeWidgetService.updateWidgetData(state);
  }

  /// Update countdown (called by a timer).
  void updateCountdown() {
    if (state.today == null) return;
    final now = DateTime.now();
    final nextIdx = state.today!.nextPrayerIndex(now);
    final timeUntil = state.today!.timeUntilNext(now);

    // If all prayers passed, recalculate for tomorrow
    if (nextIdx == -1 && state.rollingDays.length > 1) {
      final tomorrow = state.rollingDays[1];
      state = state.copyWith(
        nextPrayerIndex: 0,
        timeUntilNext: tomorrow.all[0].difference(now),
      );
    } else {
      state = state.copyWith(
        nextPrayerIndex: nextIdx,
        timeUntilNext: timeUntil,
      );
    }
  }

  /// Change calculation method.
  Future<void> setMethod(CalcMethod method, double lat, double lng) async {
    await _storage.setCalculationMethod(method.key);
    state = state.copyWith(method: method);
    calculate(lat, lng);
  }
}

final prayerTimesProvider =
    StateNotifierProvider<PrayerTimesNotifier, PrayerTimesState>((ref) {
      final service = ref.watch(prayerTimesServiceProvider);
      final storage = ref.watch(storageProvider);
      return PrayerTimesNotifier(service, storage, ref);
    });
