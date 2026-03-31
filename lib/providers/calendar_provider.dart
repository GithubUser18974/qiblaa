import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:qibla/models/islamic_event.dart';

class UpcomingEvent {
  final IslamicEvent event;
  final HijriCalendar hijriDate;
  final DateTime gregorianDate;
  final int daysRemaining;

  UpcomingEvent({
    required this.event,
    required this.hijriDate,
    required this.gregorianDate,
    required this.daysRemaining,
  });
}

final calendarProvider = Provider<List<UpcomingEvent>>((ref) {
  final today = HijriCalendar.now();
  final List<UpcomingEvent> upcoming = [];
  final now = DateTime.now();
  final todayMidnight = DateTime(now.year, now.month, now.day);

  for (final ev in kIslamicEvents) {
    int targetYear = today.hYear;
    
    // Check if event already passed this Hijri year
    if (today.hMonth > ev.month || (today.hMonth == ev.month && today.hDay > ev.day)) {
      targetYear++;
    }

    // Convert to Gregorian Date
    final gDate = HijriCalendar().hijriToGregorian(targetYear, ev.month, ev.day);
    
    // Create properly initialized Hijri object from the verified Gregorian date
    final eventHijri = HijriCalendar.fromDate(
      DateTime(gDate.year, gDate.month, gDate.day)
    );
    
    final eventMidnight = DateTime(gDate.year, gDate.month, gDate.day);
    
    final daysLeft = eventMidnight.difference(todayMidnight).inDays;
    
    upcoming.add(UpcomingEvent(
      event: ev,
      hijriDate: eventHijri,
      gregorianDate: eventMidnight,
      daysRemaining: daysLeft >= 0 ? daysLeft : 0,
    ));
  }

  // Sort by closest event
  upcoming.sort((a, b) => a.daysRemaining.compareTo(b.daysRemaining));
  return upcoming;
});
