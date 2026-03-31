import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/providers/prayer_tracker_provider.dart';
import 'package:qibla/services/prayer_tracker_service.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';
import 'package:go_router/go_router.dart';

class MonthlyChartScreen extends ConsumerStatefulWidget {
  const MonthlyChartScreen({super.key});

  @override
  ConsumerState<MonthlyChartScreen> createState() => _MonthlyChartScreenState();
}

class _MonthlyChartScreenState extends ConsumerState<MonthlyChartScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final tracker = ref.watch(prayerTrackerProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text('Monthly Progress'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMonthSelector(),
              SizedBox(height: 24),
              _buildChart(tracker),
              SizedBox(height: 32),
              _buildMonthlyStats(tracker),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Detailed History',
          style: TextStyle(
            color: context.colors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        NeuContainer(
          shape: NeuShape.raised,
          borderRadius: 12,
          depth: 3,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
                }),
                child: Icon(Icons.chevron_left, color: context.colors.textSecondary, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                DateFormat('MMM yyyy').format(_selectedMonth),
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 12),
              GestureDetector(
                onTap: () => setState(() {
                  _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                }),
                child: Icon(Icons.chevron_right, color: context.colors.textSecondary, size: 20),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChart(Map<String, Map<int, PrayerStatus>> tracker) {
    final daysInMonth = DateUtils.getDaysInMonth(_selectedMonth.year, _selectedMonth.month);
    final List<int> dailyCounts = List.generate(daysInMonth, (index) {
      final date = DateTime(_selectedMonth.year, _selectedMonth.month, index + 1);
      final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final dailyData = tracker[dateString] ?? {};
      return dailyData.values.where((s) => s == PrayerStatus.prayed).length;
    });

    final maxCount = 6;

    return NeuContainer(
      shape: NeuShape.raised,
      borderRadius: 24,
      depth: 4,
      padding: EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Prayers Per Day',
            style: TextStyle(
              color: context.colors.textDimmed,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(daysInMonth, (index) {
                final count = dailyCounts[index];
                final double heightFactor = count / maxCount;
                
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 1.5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (count > 0)
                          Container(
                            height: 180 * heightFactor,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  context.colors.accentPrimary.withValues(alpha: 0.5),
                                  context.colors.accentPrimary,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                  color: context.colors.accentPrimary.withValues(alpha: 0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          )
                        else
                          Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: context.colors.glassBorder,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        SizedBox(height: 8),
                        if ((index + 1) % 5 == 0 || index == 0 || index == daysInMonth - 1)
                          Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: context.colors.textDimmed,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        else
                          SizedBox(height: 11),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyStats(Map<String, Map<int, PrayerStatus>> tracker) {
    int totalPrayed = 0;
    int perfectDays = 0;
    int totalLoggedDays = 0;

    final daysInMonth = DateUtils.getDaysInMonth(_selectedMonth.year, _selectedMonth.month);
    for (int i = 1; i <= daysInMonth; i++) {
        final date = DateTime(_selectedMonth.year, _selectedMonth.month, i);
        final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        if (tracker.containsKey(dateString)) {
           totalLoggedDays++;
           final count = tracker[dateString]!.values.where((s) => s == PrayerStatus.prayed).length;
           totalPrayed += count;
           if (count >= 5) perfectDays++;
        }
    }

    return Column(
      children: [
        _buildStatRow('Total Prayers', '$totalPrayed', Icons.auto_awesome),
        SizedBox(height: 16),
        _buildStatRow('Perfect Days', '$perfectDays', Icons.workspace_premium),
        SizedBox(height: 16),
        _buildStatRow('Completion Rate', '${totalLoggedDays == 0 ? 0 : ((totalPrayed / (totalLoggedDays * 6)) * 100).round()}%', Icons.trending_up),
      ],
    );
  }

  Widget _buildStatRow(String title, String value, IconData icon) {
    return NeuContainer(
      shape: NeuShape.flat,
      borderRadius: 16,
      depth: 2,
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: context.colors.accentPrimary, size: 24),
          SizedBox(width: 16),
          Text(
            title,
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
