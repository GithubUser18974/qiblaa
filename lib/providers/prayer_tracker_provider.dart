import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/services/prayer_tracker_service.dart';

final prayerTrackerServiceProvider = Provider<PrayerTrackerService>((ref) {
  throw UnimplementedError('prayerTrackerServiceProvider must be overridden');
});

class PrayerTrackerNotifier
    extends StateNotifier<Map<String, Map<int, PrayerStatus>>> {
  final PrayerTrackerService _service;

  PrayerTrackerNotifier(this._service) : super({}) {
    _loadData();
  }

  void _loadData() {
    state = _service.loadTrackerData();
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  PrayerStatus getStatus(DateTime date, int prayerIndex) {
    final key = _getDateKey(date);
    return state[key]?[prayerIndex] ?? PrayerStatus.notYet;
  }

  void setStatus(DateTime date, int prayerIndex, PrayerStatus status) {
    final key = _getDateKey(date);

    // Create new copy of the current maps to ensure immutability
    final newState = Map<String, Map<int, PrayerStatus>>.from(state);
    final dailyState = Map<int, PrayerStatus>.from(newState[key] ?? {});

    dailyState[prayerIndex] = status;
    newState[key] = dailyState;

    // Update state & persist
    state = newState;
    _service.saveTrackerData(state);
  }
}

final prayerTrackerProvider = StateNotifierProvider<
  PrayerTrackerNotifier,
  Map<String, Map<int, PrayerStatus>>
>((ref) {
  final service = ref.watch(prayerTrackerServiceProvider);
  return PrayerTrackerNotifier(service);
});
