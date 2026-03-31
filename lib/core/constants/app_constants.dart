/// Kaaba coordinates (Mecca)
const double kKaabaLatitude = 21.4225;
const double kKaabaLongitude = 39.8262;

/// Location thresholds
const double kSignificantChangeKm = 10.0;

/// Prayer names
const List<String> kPrayerNames = [
  'Fajr',
  'Sunrise',
  'Dhuhr',
  'Asr',
  'Maghrib',
  'Isha',
];

/// Available Adhan audio files (without extension)
const List<Map<String, String>> kAvailableAdhans = [
  {'id': 'adhan_makkah', 'name': 'Adhan Makkah'},
  {'id': 'adhan_madinah', 'name': 'Adhan Madinah'},
  {'id': 'adhan_alafasy', 'name': 'Adhan Mishary Alafasy'},
  {'id': 'default', 'name': 'Device Default Beep'},
];

/// Notification channel IDs
const String kPrayerChannelId = 'prayer_alerts';
const String kPrayerChannelName = 'Prayer Alerts';
const String kPrayerChannelDesc = 'Notifications for daily prayer times';

const String kPrePrayerChannelId = 'pre_prayer_alerts';
const String kPrePrayerChannelName = 'Pre-Prayer Reminders';
const String kPrePrayerChannelDesc = 'Reminders before prayer times';

/// Background worker tags
const String kBackgroundSyncTag = 'com.onelinkwallet.qibla.sync';
const String kSilenceRestoreTag = 'com.onelinkwallet.qibla.restore_volume';

/// Shared preference keys
class PrefKeys {
  PrefKeys._();
  static const String calculationMethod = 'calculation_method';
  static const String latitude = 'latitude';
  static const String longitude = 'longitude';
  static const String locationName = 'location_name';
  static const String cachedPrayerTimes = 'cached_prayer_times';
  static const String notificationsEnabled = 'notifications_enabled';
  static const String prePrayerMinutes = 'pre_prayer_minutes';
  static const String autoSilenceEnabled = 'auto_silence_enabled';
  static const String autoSilenceDuration = 'auto_silence_duration';
  static const String onboardingComplete = 'onboarding_complete';
  static const String notifFajr = 'notif_fajr';
  static const String notifSunrise = 'notif_sunrise';
  static const String notifDhuhr = 'notif_dhuhr';
  static const String notifAsr = 'notif_asr';
  static const String notifMaghrib = 'notif_maghrib';
  static const String notifIsha = 'notif_isha';
  static const String selectedAdhan = 'selected_adhan';
  static const String themeMode = 'theme_mode';

  // Tasbeeh
  static const String tasbeehCount = 'tasbeeh_count';
  static const String tasbeehGoal = 'tasbeeh_goal';
  static const String tasbeehDhikrId = 'tasbeeh_dhikr_id';
}

/// Default auto-silence duration in minutes
const int kDefaultSilenceDuration = 25;

/// Default pre-prayer warning in minutes
const int kDefaultPrePrayerMinutes = 15;

/// Qibla alignment tolerance (degrees)
const double kQiblaAlignmentTolerance = 3.0;
