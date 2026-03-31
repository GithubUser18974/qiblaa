import 'package:hijri/hijri_calendar.dart';

void main() {
  try {
    HijriCalendar.setLocal('en');
    var h = HijriCalendar.now();
    print("English: " + h.longMonthName);

    HijriCalendar.setLocal('ar');
    var h2 = HijriCalendar.now();
    print("Arabic: " + h2.longMonthName);
  } catch (e, st) {
    print("Error: $e");
    print(st);
  }
}
