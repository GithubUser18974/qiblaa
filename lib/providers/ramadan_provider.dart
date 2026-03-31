import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:qibla/providers/prayer_times_provider.dart';

class RamadanState {
  final bool isRamadan;
  final int ramadanDay;
  final DateTime? currentIftar;
  final DateTime? currentImsak;
  final Duration? timeToIftar;
  final Duration? timeToImsak;

  const RamadanState({
    this.isRamadan = false,
    this.ramadanDay = 0,
    this.currentIftar,
    this.currentImsak,
    this.timeToIftar,
    this.timeToImsak,
  });

  RamadanState copyWith({
    bool? isRamadan,
    int? ramadanDay,
    DateTime? currentIftar,
    DateTime? currentImsak,
    Duration? timeToIftar,
    Duration? timeToImsak,
  }) {
    return RamadanState(
      isRamadan: isRamadan ?? this.isRamadan,
      ramadanDay: ramadanDay ?? this.ramadanDay,
      currentIftar: currentIftar ?? this.currentIftar,
      currentImsak: currentImsak ?? this.currentImsak,
      timeToIftar: timeToIftar ?? this.timeToIftar,
      timeToImsak: timeToImsak ?? this.timeToImsak,
    );
  }
}

class RamadanNotifier extends StateNotifier<RamadanState> {
  final Ref ref;

  RamadanNotifier(this.ref) : super(const RamadanState());

  void update() {
    final hijri = HijriCalendar.now();
    final isRamadan = hijri.hMonth == 9;
    final ramadanDay = isRamadan ? hijri.hDay : 0;

    final prayerState = ref.read(prayerTimesProvider);
    final now = DateTime.now();

    DateTime? iftar;
    DateTime? imsak;
    Duration? toIftar;
    Duration? toImsak;

    if (prayerState.today != null) {
      if (prayerState.today!.maghrib.isAfter(now)) {
        iftar = prayerState.today!.maghrib;
        toIftar = iftar.difference(now);
      } else if (prayerState.rollingDays.length > 1) {
        iftar = prayerState.rollingDays[1].maghrib;
        toIftar = iftar.difference(now);
      }

      if (prayerState.today!.fajr.isAfter(now)) {
        imsak = prayerState.today!.fajr;
        toImsak = imsak.difference(now);
      } else if (prayerState.rollingDays.length > 1) {
        imsak = prayerState.rollingDays[1].fajr;
        toImsak = imsak.difference(now);
      }
    }

    state = state.copyWith(
      isRamadan: isRamadan,
      ramadanDay: ramadanDay,
      currentIftar: iftar,
      currentImsak: imsak,
      timeToIftar: toIftar,
      timeToImsak: toImsak,
    );
  }
}

final ramadanProvider = StateNotifierProvider<RamadanNotifier, RamadanState>((
  ref,
) {
  final notifier = RamadanNotifier(ref);

  // Update state whenever prayerTimesProvider changes
  ref.listen(prayerTimesProvider, (previous, next) {
    notifier.update();
  });

  return notifier;
});
