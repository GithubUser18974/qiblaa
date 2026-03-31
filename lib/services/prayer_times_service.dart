import 'package:adhan_dart/adhan_dart.dart';
import 'package:intl/intl.dart';

/// Prayer time data for a single day.
class DayPrayerTimes {
  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  DayPrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  List<DateTime> get all => [fajr, sunrise, dhuhr, asr, maghrib, isha];

  String formattedTime(int index) {
    final time = all[index];
    return DateFormat.jm().format(time);
  }

  /// Which prayer is next (0-5)? Returns -1 if all passed.
  int nextPrayerIndex(DateTime now) {
    for (var i = 0; i < all.length; i++) {
      if (all[i].isAfter(now)) return i;
    }
    return -1;
  }

  /// Remaining time until next prayer.
  Duration? timeUntilNext(DateTime now) {
    final idx = nextPrayerIndex(now);
    if (idx < 0) return null;
    return all[idx].difference(now);
  }

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'fajr': fajr.toIso8601String(),
    'sunrise': sunrise.toIso8601String(),
    'dhuhr': dhuhr.toIso8601String(),
    'asr': asr.toIso8601String(),
    'maghrib': maghrib.toIso8601String(),
    'isha': isha.toIso8601String(),
  };

  factory DayPrayerTimes.fromJson(Map<String, dynamic> json) => DayPrayerTimes(
    date: DateTime.parse(json['date'] as String),
    fajr: DateTime.parse(json['fajr'] as String),
    sunrise: DateTime.parse(json['sunrise'] as String),
    dhuhr: DateTime.parse(json['dhuhr'] as String),
    asr: DateTime.parse(json['asr'] as String),
    maghrib: DateTime.parse(json['maghrib'] as String),
    isha: DateTime.parse(json['isha'] as String),
  );
}

/// Supported calculation methods.
enum CalcMethod {
  egyptian('Egyptian General Authority', 'egyptian'),
  ummAlQura('Umm Al-Qura, Makkah', 'umm_al_qura'),
  muslimWorldLeague('Muslim World League', 'mwl'),
  isna('ISNA (North America)', 'isna'),
  karachi('University of Karachi', 'karachi'),
  tehran('Institute of Tehran', 'tehran'),
  kuwait('Kuwait', 'kuwait'),
  qatar('Qatar', 'qatar'),
  singapore('Singapore', 'singapore'),
  turkiye('Turkey (Diyanet)', 'turkiye'),
  dubai('Dubai', 'dubai');

  final String displayName;
  final String key;
  const CalcMethod(this.displayName, this.key);

  static CalcMethod fromKey(String key) {
    return CalcMethod.values.firstWhere(
      (m) => m.key == key,
      orElse: () => CalcMethod.egyptian,
    );
  }
}

/// Offline prayer times calculation using adhan_dart.
class PrayerTimesService {
  /// Get adhan_dart CalculationParameters for a method.
  CalculationParameters _parametersFor(CalcMethod method) {
    switch (method) {
      case CalcMethod.egyptian:
        return CalculationMethodParameters.egyptian();
      case CalcMethod.ummAlQura:
        return CalculationMethodParameters.ummAlQura();
      case CalcMethod.muslimWorldLeague:
        return CalculationMethodParameters.muslimWorldLeague();
      case CalcMethod.isna:
        return CalculationMethodParameters.northAmerica();
      case CalcMethod.karachi:
        return CalculationMethodParameters.karachi();
      case CalcMethod.tehran:
        return CalculationMethodParameters.tehran();
      case CalcMethod.kuwait:
        return CalculationMethodParameters.kuwait();
      case CalcMethod.qatar:
        return CalculationMethodParameters.qatar();
      case CalcMethod.singapore:
        return CalculationMethodParameters.singapore();
      case CalcMethod.turkiye:
        return CalculationMethodParameters.turkiye();
      case CalcMethod.dubai:
        return CalculationMethodParameters.dubai();
    }
  }

  /// Calculate prayer times for a single day.
  DayPrayerTimes calculateForDay(
    double latitude,
    double longitude,
    DateTime date,
    CalcMethod method,
  ) {
    final coordinates = Coordinates(latitude, longitude);
    final params = _parametersFor(method);
    final pt = PrayerTimes(
      date: date,
      coordinates: coordinates,
      calculationParameters: params,
    );

    return DayPrayerTimes(
      date: date,
      fajr: pt.fajr.toLocal(),
      sunrise: pt.sunrise.toLocal(),
      dhuhr: pt.dhuhr.toLocal(),
      asr: pt.asr.toLocal(),
      maghrib: pt.maghrib.toLocal(),
      isha: pt.isha.toLocal(),
    );
  }

  /// Generate prayer times for a rolling window of [days].
  List<DayPrayerTimes> generateRolling(
    double latitude,
    double longitude,
    CalcMethod method, {
    int days = 30,
  }) {
    final now = DateTime.now();
    return List.generate(days, (i) {
      final date = now.add(Duration(days: i));
      return calculateForDay(latitude, longitude, date, method);
    });
  }

  /// Auto-detect calculation method based on region/coordinates.
  CalcMethod autoDetectMethod(double latitude, double longitude) {
    // Middle East & North Africa
    if (latitude >= 15 &&
        latitude <= 40 &&
        longitude >= 30 &&
        longitude <= 60) {
      if (longitude >= 34 &&
          longitude <= 56 &&
          latitude >= 15 &&
          latitude <= 32) {
        return CalcMethod.ummAlQura;
      }
      if (longitude >= 24 &&
          longitude <= 37 &&
          latitude >= 22 &&
          latitude <= 32) {
        return CalcMethod.egyptian;
      }
      if (latitude >= 36 &&
          latitude <= 42 &&
          longitude >= 26 &&
          longitude <= 45) {
        return CalcMethod.turkiye;
      }
      return CalcMethod.ummAlQura;
    }
    // South-East Asia
    if (latitude >= -10 &&
        latitude <= 8 &&
        longitude >= 95 &&
        longitude <= 142) {
      return CalcMethod.singapore;
    }
    // Pakistan / India / Bangladesh
    if (latitude >= 5 &&
        latitude <= 38 &&
        longitude >= 60 &&
        longitude <= 100) {
      return CalcMethod.karachi;
    }
    // Europe
    if (latitude >= 35 &&
        latitude <= 72 &&
        longitude >= -10 &&
        longitude <= 40) {
      return CalcMethod.muslimWorldLeague;
    }
    // North America
    if (latitude >= 15 &&
        latitude <= 72 &&
        longitude >= -170 &&
        longitude <= -50) {
      return CalcMethod.isna;
    }
    return CalcMethod.muslimWorldLeague;
  }
}
