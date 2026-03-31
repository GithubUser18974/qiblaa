import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qibla/core/constants/app_constants.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/providers/location_provider.dart';
import 'package:qibla/providers/prayer_times_provider.dart';
import 'package:qibla/providers/prayer_tracker_provider.dart';
import 'package:qibla/providers/settings_provider.dart';
import 'package:qibla/services/prayer_times_service.dart';
import 'package:qibla/shared/widgets/neumorphic_card.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';

class PrayerTimesScreen extends ConsumerStatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  ConsumerState<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends ConsumerState<PrayerTimesScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prayer = ref.watch(prayerTimesProvider);
    final settings = ref.watch(settingsProvider);
    final loc = ref.watch(locationProvider);
    ref.watch(prayerTrackerProvider); // Rebuild on status changes

    final icons = [
      Icons.nightlight_round,
      Icons.wb_sunny_outlined,
      Icons.wb_sunny_rounded,
      Icons.wb_twilight_rounded,
      Icons.nights_stay_outlined,
      Icons.dark_mode_rounded,
    ];

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ─── Header ───
            Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                   Expanded(
                    child: Text(
                      'Prayer Times',
                      style: TextStyle(
                        color: context.colors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // Method selector
                  GestureDetector(
                    onTap: () => _showMethodPicker(context, prayer, loc),
                    child: NeuContainer(
                      shape: NeuShape.raised,
                      borderRadius: 12,
                      depth: 3,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                           Icon(
                            Icons.tune_rounded,
                            color: context.colors.accentPrimary,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            prayer.method.displayName.length > 15
                                ? '${prayer.method.displayName.substring(0, 15)}...'
                                : prayer.method.displayName,
                            style:  TextStyle(
                              color: context.colors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // ─── Day Navigation ───
            if (prayer.rollingDays.isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed:
                          _currentPage > 0
                              ? () {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                              : null,
                      icon: Icon(
                        Icons.chevron_left_rounded,
                        color:
                            _currentPage > 0
                                ? context.colors.textPrimary
                                : context.colors.textDimmed,
                      ),
                    ),
                    Text(
                      _currentPage == 0
                          ? 'Today'
                          : _currentPage == 1
                          ? 'Tomorrow'
                          : DateFormat(
                            'EEE, MMM d',
                          ).format(prayer.rollingDays[_currentPage].date),
                      style:  TextStyle(
                        color: context.colors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      onPressed:
                          _currentPage < prayer.rollingDays.length - 1
                              ? () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                              : null,
                      icon: Icon(
                        Icons.chevron_right_rounded,
                        color:
                            _currentPage < prayer.rollingDays.length - 1
                                ? context.colors.textPrimary
                                : context.colors.textDimmed,
                      ),
                    ),
                  ],
                ),
              ),

            SizedBox(height: 12),

            // ─── Prayer Cards (swiping) ───
            Expanded(
              child:
                  prayer.rollingDays.isEmpty
                      ?  Center(
                        child: CircularProgressIndicator(
                          color: context.colors.accentPrimary,
                        ),
                      )
                      : PageView.builder(
                        controller: _pageController,
                        itemCount: prayer.rollingDays.length,
                        onPageChanged: (i) => setState(() => _currentPage = i),
                        itemBuilder: (context, dayIdx) {
                          final day = prayer.rollingDays[dayIdx];
                          final now = DateTime.now();
                          final isToday =
                              day.date.year == now.year &&
                              day.date.month == now.month &&
                              day.date.day == now.day;
                          final nextIdx =
                              isToday ? day.nextPrayerIndex(now) : -1;

                          return ListView.builder(
                            padding: EdgeInsets.fromLTRB(20, 0, 20, 120),
                            itemCount: 6,
                            itemBuilder: (context, i) {
                              final pTime = day.all[i];
                              final isPast = pTime.isBefore(now);

                              final status = ref
                                  .read(prayerTrackerProvider.notifier)
                                  .getStatus(day.date, i);

                              return Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: NeuPrayerCard(
                                  prayerName: kPrayerNames[i],
                                  time: day.formattedTime(i),
                                  icon: icons[i],
                                  accentColor: context.colors.prayerColor(i),
                                  isActive:
                                      isToday &&
                                      day.all[i].isBefore(now) &&
                                      (i == 5 || day.all[i + 1].isAfter(now)),
                                  isNext: i == nextIdx,
                                  isPast: isPast,
                                  status: status,
                                  notificationEnabled:
                                      settings.prayerNotifications[i],
                                  onNotificationToggle: () {
                                    ref
                                        .read(settingsProvider.notifier)
                                        .togglePrayerNotification(i);
                                  },
                                  onStatusChange: (newStatus) {
                                    ref
                                        .read(prayerTrackerProvider.notifier)
                                        .setStatus(day.date, i, newStatus);

                                    // Optional: haptic feedback or snackbar
                                  },
                                ),
                              );
                            },
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMethodPicker(
    BuildContext context,
    PrayerTimesState prayer,
    LocationState loc,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.colors.textDimmed,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 16),
               Text(
                'Calculation Method',
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 12),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children:
                      CalcMethod.values.map((m) {
                        final isSelected = m == prayer.method;
                        return ListTile(
                          onTap: () {
                            if (loc.hasLocation) {
                              ref
                                  .read(prayerTimesProvider.notifier)
                                  .setMethod(m, loc.latitude!, loc.longitude!);
                            }
                            Navigator.pop(context);
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          selected: isSelected,
                          selectedTileColor: context.colors.accentPrimary.withValues(
                            alpha: 0.1,
                          ),
                          leading: Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color:
                                isSelected
                                    ? context.colors.accentPrimary
                                    : context.colors.textDimmed,
                          ),
                          title: Text(
                            m.displayName,
                            style: TextStyle(
                              color:
                                  isSelected
                                      ? context.colors.accentPrimary
                                      : context.colors.textPrimary,
                              fontWeight:
                                  isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
