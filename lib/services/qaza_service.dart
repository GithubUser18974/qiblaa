import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class QazaService {
  final SharedPreferences _prefs;
  static const String _key = 'qaza_tracker_data';

  QazaService(this._prefs);

  Map<int, int> loadQazaData() {
    final str = _prefs.getString(_key);
    if (str == null) {
      // Default to 0 mapped missed prayers for Fajr through Isha
      return {0: 0, 1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    }
    try {
      final Map<String, dynamic> decoded = jsonDecode(str);
      final Map<int, int> result = {};
      decoded.forEach((key, value) {
        result[int.parse(key)] = value as int;
      });
      // Ensure all 6 standard prayers are present
      for (int i = 0; i < 6; i++) {
        if (!result.containsKey(i)) result[i] = 0;
      }
      return result;
    } catch (e) {
      return {0: 0, 1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    }
  }

  Future<void> saveQazaData(Map<int, int> data) async {
    final Map<String, dynamic> toEncode = {};
    data.forEach((key, value) {
      toEncode[key.toString()] = value;
    });
    await _prefs.setString(_key, jsonEncode(toEncode));
  }
}
