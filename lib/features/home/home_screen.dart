import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:qibla/core/constants/app_constants.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/providers/location_provider.dart';
import 'package:qibla/providers/prayer_times_provider.dart';
import 'package:qibla/providers/ramadan_provider.dart';
import 'package:qibla/providers/calendar_provider.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      ref.read(prayerTimesProvider.notifier).updateCountdown();
    });

    // Trigger location fetch + prayer time calculation on first load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initData();
    });
  }

  Future<void> _initData() async {
    final loc = ref.read(locationProvider);
    if (!loc.hasLocation) {
      await ref.read(locationProvider.notifier).requestLocation();
    }
    final updatedLoc = ref.read(locationProvider);
    if (updatedLoc.hasLocation) {
      ref
          .read(prayerTimesProvider.notifier)
          .calculate(updatedLoc.latitude!, updatedLoc.longitude!);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration? d) {
    if (d == null || d.isNegative) return '--:--:--';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final loc = ref.watch(locationProvider);
    final prayer = ref.watch(prayerTimesProvider);
    final ramadan = ref.watch(ramadanProvider);
    final calendarEvents = ref.watch(calendarProvider);
    final hijri = HijriCalendar.now();

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Header ───
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Assalamu Alaikum',
                          style: TextStyle(
                            color: context.colors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 2),
                        ShaderMask(
                          shaderCallback:
                              (bounds) =>
                                  context.colors.accentGradient.createShader(bounds),
                          child: Text(
                            'Qibla',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Location chip
                  NeuContainer(
                    shape: NeuShape.raised,
                    borderRadius: 14,
                    depth: 4,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: context.colors.accentPrimary,
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          loc.locationName ?? 'Locating...',
                          style: TextStyle(
                            color: context.colors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 6),
              // Hijri date
              Text(
                '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} AH',
                style: TextStyle(
                  color: context.colors.textDimmed,
                  fontSize: 13,
                ),
              ),

              SizedBox(height: 16),

              // ─── Ramadan Overlay ───
              if (ramadan.isRamadan) ...[
                _buildRamadanOverlay(ramadan),
                SizedBox(height: 24),
              ],

              // ─── Next Prayer Card ───
              if (prayer.today != null && prayer.nextPrayerIndex >= 0)
                _buildNextPrayerCard(prayer),

              SizedBox(height: 24),

              // ─── Quick Actions ───
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.explore_rounded,
                      label: 'Qibla',
                      gradient: context.colors.accentGradient,
                      onTap: () => context.go('/qibla'),
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.access_time_rounded,
                      label: 'All Times',
                      gradient: context.colors.goldGradient,
                      onTap: () => context.go('/prayer-times'),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 24),

              Text(
                'Upcoming Event',
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 14),
              _buildUpcomingEventCard(calendarEvents),
              
              SizedBox(height: 24),

              // ─── Today's Prayer Times ───
              Text(
                'Today\'s Schedule',
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 14),

              if (prayer.today != null)
                ...List.generate(6, (i) {
                  final icons = [
                    Icons.nightlight_round,
                    Icons.wb_sunny_outlined,
                    Icons.wb_sunny_rounded,
                    Icons.wb_twilight_rounded,
                    Icons.nights_stay_outlined,
                    Icons.dark_mode_rounded,
                  ];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: _MiniPrayerRow(
                      name: kPrayerNames[i],
                      time: prayer.today!.formattedTime(i),
                      icon: icons[i],
                      color: context.colors.prayerColor(i),
                      isNext: i == prayer.nextPrayerIndex,
                      isPassed: prayer.today!.all[i].isBefore(DateTime.now()),
                    ),
                  );
                }),

              if (prayer.isLoading || prayer.today == null)
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(
                      color: context.colors.accentPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextPrayerCard(PrayerTimesState prayer) {
    final nextIdx = prayer.nextPrayerIndex;
    final color = context.colors.prayerColor(nextIdx);

    return NeuAccentContainer(
      borderGradient: LinearGradient(
        colors: [color, color.withValues(alpha: 0.4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NEXT PRAYER',
                    style: TextStyle(
                      color: context.colors.textDimmed,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    kPrayerNames[nextIdx],
                    style: TextStyle(
                      color: color,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Text(
                prayer.today!.formattedTime(nextIdx),
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          // Countdown
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: context.colors.background.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                _formatDuration(prayer.timeUntilNext),
                style: TextStyle(
                  color: color,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRamadanOverlay(RamadanState state) {
    return GestureDetector(
      onTap: () => context.go('/ramadan'),
      child: NeuContainer(
        shape: NeuShape.raised,
        borderRadius: 16,
        depth: 3,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(
              Icons.nights_stay_rounded,
              color: context.colors.accentPrimary,
              size: 28,
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ramadan Hub',
                    style: TextStyle(
                      color: context.colors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Day ${state.ramadanDay} • Fasting progress, Taraweeh',
                    style: TextStyle(
                      color: context.colors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.colors.textDimmed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingEventCard(List<UpcomingEvent> events) {
    if (events.isEmpty) return const SizedBox.shrink();
    final next = events.first;
    
    return GestureDetector(
      onTap: () => context.push('/calendar'),
      child: NeuContainer(
        shape: NeuShape.raised,
        borderRadius: 16,
        depth: 3,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colors.accentPrimary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.event_note_rounded,
                color: context.colors.accentPrimary,
                size: 24,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    next.event.name,
                    style: TextStyle(
                      color: context.colors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    next.daysRemaining == 0 ? 'Happening Today' : 'In ${next.daysRemaining} days',
                    style: TextStyle(
                      color: context.colors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.colors.textDimmed,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: NeuContainer(
        shape: NeuShape.raised,
        depth: 5,
        borderRadius: 18,
        padding: EdgeInsets.all(18),
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (bounds) => gradient.createShader(bounds),
              child: Icon(icon, size: 32, color: Colors.white),
            ),
            SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                color: context.colors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniPrayerRow extends StatelessWidget {
  final String name;
  final String time;
  final IconData icon;
  final Color color;
  final bool isNext;
  final bool isPassed;

  const _MiniPrayerRow({
    required this.name,
    required this.time,
    required this.icon,
    required this.color,
    this.isNext = false,
    this.isPassed = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: isNext ? context.colors.raised(depth: 4) : [],
        border: Border.all(
          color: isNext ? color.withValues(alpha: 0.5) : context.colors.glassBorder,
          width: isNext ? 1.2 : 0.5,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: isPassed ? context.colors.textDimmed : color, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                color: isPassed ? context.colors.textDimmed : context.colors.textPrimary,
                fontSize: 15,
                fontWeight: isNext ? FontWeight.w600 : FontWeight.w400,
                decoration: isPassed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          if (isNext)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              margin: EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'NEXT',
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          Text(
            time,
            style: TextStyle(
              color: isPassed ? context.colors.textDimmed : context.colors.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
