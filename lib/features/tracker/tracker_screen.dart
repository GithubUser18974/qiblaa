import 'package:flutter/material.dart';
import 'package:qibla/core/constants/app_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/providers/prayer_tracker_provider.dart';
import 'package:qibla/services/prayer_tracker_service.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';
import 'package:qibla/features/tracker/qaza_tracker_view.dart';
import 'package:go_router/go_router.dart';

class TrackerScreen extends ConsumerStatefulWidget {
  const TrackerScreen({super.key});

  @override
  ConsumerState<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends ConsumerState<TrackerScreen> {
  DateTime _selectedMonth = DateTime.now();
  DateTime _selectedDate = DateTime.now();
  int _currentTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tracker = ref.watch(prayerTrackerProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: _buildHeaderControls(),
            ),

            // Main Content
            Expanded(
              child: _currentTabIndex == 0
                  ? ListView(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        // Summary Cards
                        _buildSummaryCards(tracker),
                        SizedBox(height: 24),

                        // Calendar View
                        _buildCalendarView(tracker),
                        SizedBox(height: 24),

                        // Daily Details
                        _buildDailyPrayerList(tracker),

                        SizedBox(height: 100), // Bottom padding
                      ],
                    )
                  : const QazaTrackerView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderControls() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _currentTabIndex == 0 ? 'Daily Log' : 'Qaza Tracker',
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (_currentTabIndex == 0) _buildMonthSelector(),
          ],
        ),
        SizedBox(height: 16),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: context.colors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentTabIndex = 0),
                  child: NeuContainer(
                    shape: _currentTabIndex == 0 ? NeuShape.pressed : NeuShape.flat,
                    borderRadius: 12,
                    depth: _currentTabIndex == 0 ? 3 : 0,
                    color: _currentTabIndex == 0 ? context.colors.surface : Colors.transparent,
                    child: Center(
                      child: Text(
                        'Daily Log',
                        style: TextStyle(
                          color: _currentTabIndex == 0 ? context.colors.accentPrimary : context.colors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentTabIndex = 1),
                  child: NeuContainer(
                    shape: _currentTabIndex == 1 ? NeuShape.pressed : NeuShape.flat,
                    borderRadius: 12,
                    depth: _currentTabIndex == 1 ? 3 : 0,
                    color: _currentTabIndex == 1 ? context.colors.surface : Colors.transparent,
                    child: Center(
                      child: Text(
                        'Make-up (Qaza)',
                        style: TextStyle(
                          color: _currentTabIndex == 1 ? context.colors.accentPrimary : context.colors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMonthSelector() {
    return NeuContainer(
      shape: NeuShape.raised,
      borderRadius: 12,
      depth: 3,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedMonth = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month - 1,
                );
              });
            },
            child: Icon(
              Icons.chevron_left,
              color: context.colors.textSecondary,
              size: 20,
            ),
          ),
          SizedBox(width: 8),
          Text(
            DateFormat('MMM yyyy').format(_selectedMonth),
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedMonth = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month + 1,
                );
              });
            },
            child: Icon(
              Icons.chevron_right,
              color: context.colors.textSecondary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(Map<String, Map<int, PrayerStatus>> tracker) {
    // Calculate stats for current month
    int totalPrayed = 0;
    int totalMissed = 0;
    int totalLogged = 0;

    tracker.forEach((dateString, dailyData) {
      final dateParts = dateString.split('-');
      if (dateParts.length == 3) {
        final year = int.tryParse(dateParts[0]) ?? 0;
        final month = int.tryParse(dateParts[1]) ?? 0;

        if (year == _selectedMonth.year && month == _selectedMonth.month) {
          for (final status in dailyData.values) {
            if (status == PrayerStatus.prayed) totalPrayed++;
            if (status == PrayerStatus.missed) totalMissed++;
            if (status != PrayerStatus.notYet) totalLogged++;
          }
        }
      }
    });

    final int hitRate =
        totalLogged > 0 ? ((totalPrayed / totalLogged) * 100).round() : 0;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Hit Rate',
            '$hitRate%',
            Icons.percent,
            context.colors.accentPrimary,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Prayed',
            '$totalPrayed',
            Icons.check_circle_outline,
            Colors.green,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Missed',
            '$totalMissed',
            Icons.cancel_outlined,
            Colors.redAccent,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return NeuContainer(
      shape: NeuShape.raised,
      borderRadius: 16,
      depth: 4,
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: context.colors.textDimmed,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarView(Map<String, Map<int, PrayerStatus>> tracker) {
    // Generate days for the selected month
    final daysInMonth = DateUtils.getDaysInMonth(
      _selectedMonth.year,
      _selectedMonth.month,
    );
    final firstDayOffset =
        DateTime(_selectedMonth.year, _selectedMonth.month, 1).weekday -
        1; // 0=Monday, 6=Sunday

    // Total cells in the grid
    final totalCells = daysInMonth + firstDayOffset;
    final int rowCount = (totalCells / 7).ceil();

    return NeuContainer(
      shape: NeuShape.raised,
      borderRadius: 20,
      depth: 5,
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Overview',
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 16),

          // Day Headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children:
                ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((day) {
                  return Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: TextStyle(
                          color: context.colors.textDimmed,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
          ),
          SizedBox(height: 8),

          // Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rowCount * 7,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              // Empty cells before the first of the month
              if (index < firstDayOffset ||
                  index >= daysInMonth + firstDayOffset) {
                return SizedBox();
              }

              final day = index - firstDayOffset + 1;
              final date = DateTime(
                _selectedMonth.year,
                _selectedMonth.month,
                day,
              );
              final dateString =
                  '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

              final dailyData = tracker[dateString] ?? {};

              final isSelected =
                  date.year == _selectedDate.year &&
                  date.month == _selectedDate.month &&
                  date.day == _selectedDate.day;

              // Calculate completion score
              int prayedCount = 0;
              for (final p in dailyData.values) {
                if (p == PrayerStatus.prayed) prayedCount++;
              }

              const totalPrayers = 6; // 6 standard times
              final double completion = prayedCount / totalPrayers;

              Color cellColor = context.colors.glassBorder;
              if (completion > 0) {
                cellColor =
                    Color.lerp(
                      context.colors.accentPrimary.withValues(alpha: 0.2),
                      context.colors.accentPrimary,
                      completion,
                    )!;
              }

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDate = date;
                  });
                },
                child: NeuContainer(
                  shape:
                      isSelected
                          ? NeuShape.concave
                          : (completion == 0 ? NeuShape.pressed : NeuShape.flat),
                  borderRadius: 8,
                  depth: isSelected ? 4 : 2,
                  color: cellColor,
                  customBorder:
                      isSelected
                          ? Border.all(color: context.colors.accentPrimary, width: 2)
                          : null,
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        color:
                            completion == 0 && !isSelected
                                ? context.colors.textDimmed
                                : Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDailyPrayerList(Map<String, Map<int, PrayerStatus>> tracker) {
    final dateString =
        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
    final dailyData = tracker[dateString] ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Text(
                DateFormat('EEEE, MMM d').format(_selectedDate),
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  context.push('/tracker/charts');
                },
                icon: Icon(Icons.bar_chart, size: 18),
                label: Text('Statistics'),
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.accentPrimary,
                ),
              ),
            ],
          ),
        ),
        ...List.generate(kPrayerNames.length, (index) {
          final name = kPrayerNames[index];
          final status = dailyData[index] ?? PrayerStatus.notYet;

          return Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: _buildPrayerTile(index, name, status),
          );
        }),
      ],
    );
  }

  Widget _buildPrayerTile(int index, String name, PrayerStatus status) {
    Color statusColor;

    switch (status) {
      case PrayerStatus.prayed:
        statusColor = Colors.green;
        break;
      case PrayerStatus.missed:
        statusColor = Colors.redAccent;
        break;
      case PrayerStatus.late:
        statusColor = Colors.orange;
        break;
      default:
        statusColor = context.colors.textDimmed;
    }

    return NeuContainer(
      shape: NeuShape.flat,
      borderRadius: 16,
      depth: 2,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: context.colors.prayerColor(index).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.access_time_filled,
              color: context.colors.prayerColor(index),
              size: 20,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  status == PrayerStatus.notYet
                      ? 'Not logged'
                      : status.name.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          // Status Toggles
          Row(
            children: [
              _buildIconButton(
                Icons.check_circle,
                status == PrayerStatus.prayed ? Colors.green : context.colors.textDimmed,
                () => _updateStatus(index, PrayerStatus.prayed),
                status == PrayerStatus.prayed,
              ),
              SizedBox(width: 8),
              _buildIconButton(
                Icons.cancel,
                status == PrayerStatus.missed ? Colors.redAccent : context.colors.textDimmed,
                () => _updateStatus(index, PrayerStatus.missed),
                status == PrayerStatus.missed,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(
    IconData icon,
    Color color,
    VoidCallback onTap,
    bool isActive,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: NeuContainer(
        shape: isActive ? NeuShape.pressed : NeuShape.raised,
        borderRadius: 10,
        depth: isActive ? 2 : 3,
        padding: EdgeInsets.all(8),
        color: isActive ? color.withValues(alpha: 0.2) : null,
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  void _updateStatus(int prayerIndex, PrayerStatus newStatus) {
    // If clicking same status, toggle back to notYet
    final currentStatus = ref.read(prayerTrackerProvider.notifier).getStatus(
      _selectedDate,
      prayerIndex,
    );

    final statusToSet = currentStatus == newStatus ? PrayerStatus.notYet : newStatus;

    ref.read(prayerTrackerProvider.notifier).setStatus(
      _selectedDate,
      prayerIndex,
      statusToSet,
    );
  }
}
