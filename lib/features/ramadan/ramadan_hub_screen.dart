import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/providers/ramadan_provider.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';

class RamadanHubScreen extends ConsumerStatefulWidget {
  const RamadanHubScreen({super.key});

  @override
  ConsumerState<RamadanHubScreen> createState() => _RamadanHubScreenState();
}

class _RamadanHubScreenState extends ConsumerState<RamadanHubScreen> {
  Timer? _timer;
  int _taraweehCount = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      ref.read(ramadanProvider.notifier).update();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final ramadan = ref.watch(ramadanProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/');
                      }
                    },
                    child: NeuContainer(
                      shape: NeuShape.raised,
                      borderRadius: 12,
                      depth: 3,
                      padding: EdgeInsets.all(12),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: context.colors.textSecondary,
                        size: 20,
                      ),
                    ),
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
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (ramadan.isRamadan)
                          Text(
                            'Day ${ramadan.ramadanDay} of Ramadan',
                            style: TextStyle(
                              color: context.colors.accentPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 20),
                children: [
                  if (!ramadan.isRamadan) _buildNotRamadanWarning(),
                  if (ramadan.isRamadan) ...[
                    // Fasting Circle
                    _buildFastingCard(ramadan),
                    SizedBox(height: 24),

                    // Taraweeh Tracker
                    _buildTaraweehTracker(),
                    SizedBox(height: 24),

                    // Daily Ayah
                    _buildDailyAyah(),
                  ],
                  SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotRamadanWarning() {
    return NeuContainer(
      shape: NeuShape.raised,
      borderRadius: 16,
      depth: 4,
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.nights_stay_rounded,
            size: 48,
            color: context.colors.textDimmed,
          ),
          SizedBox(height: 16),
          Text(
            'It is currently outside the month of Ramadan.\nExplore features when the blessed month arrives.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 16,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFastingCard(RamadanState state) {
    final now = DateTime.now();
    bool isFasting = false;
    String title = 'Loading...';
    String timeStr = '--:--';
    double progress = 0.0;

    if (state.currentImsak != null && state.currentIftar != null) {
      if (now.isAfter(state.currentImsak!) &&
          now.isBefore(state.currentIftar!)) {
        isFasting = true;
        title = 'Time to Iftar';
        if (state.timeToIftar != null) {
          timeStr = _formatDuration(state.timeToIftar!);
          final totalFast = state.currentIftar!.difference(state.currentImsak!);
          final elapsed = now.difference(state.currentImsak!);
          progress = elapsed.inMinutes / totalFast.inMinutes;
        }
      } else {
        isFasting = false;
        title = 'Time to Imsak';
        if (state.timeToImsak != null) {
          timeStr = _formatDuration(state.timeToImsak!);
          // Approximation for non-fasting window progress
          final totalNight = state.currentImsak!.difference(
            now.subtract(const Duration(hours: 12)),
          );
          final elapsed = now.difference(
            now.subtract(const Duration(hours: 12)),
          );
          progress = (elapsed.inMinutes / totalNight.inMinutes).clamp(0.0, 1.0);
        }
      }
    }

    return NeuContainer(
      shape: NeuShape.raised,
      borderRadius: 24,
      depth: 5,
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            isFasting ? 'Fasting' : 'Eating Window',
            style: TextStyle(
              color: context.colors.accentPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 24),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 160,
                height: 160,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 12,
                  backgroundColor: context.colors.shadowDark,
                  color:
                      isFasting ? context.colors.accentPrimary : Colors.greenAccent,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: context.colors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    timeStr,
                    style: TextStyle(
                      color: context.colors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaraweehTracker() {
    return NeuContainer(
      shape: NeuShape.raised,
      borderRadius: 16,
      depth: 4,
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Taraweeh',
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$_taraweehCount Rakaat',
                style: TextStyle(
                  color: context.colors.accentPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [_buildTaraweehButton(8), _buildTaraweehButton(20)],
          ),
        ],
      ),
    );
  }

  Widget _buildTaraweehButton(int count) {
    final isSelected = _taraweehCount == count;
    return GestureDetector(
      onTap: () {
        setState(() {
          _taraweehCount = isSelected ? 0 : count;
        });
      },
      child: NeuContainer(
        shape: isSelected ? NeuShape.pressed : NeuShape.raised,
        borderRadius: 12,
        depth: 3,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        color:
            isSelected ? context.colors.accentPrimary.withValues(alpha: 0.1) : null,
        child: Text(
          '$count',
          style: TextStyle(
            color: isSelected ? context.colors.accentPrimary : context.colors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildDailyAyah() {
    return NeuContainer(
      shape: NeuShape.raised,
      borderRadius: 16,
      depth: 4,
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                color: context.colors.accentPrimary,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Verse of the Day',
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            '"O you who have believed, decreed upon you is fasting as it was decreed upon those before you that you may become righteous."\n\n— Quran 2:183',
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 15,
              height: 1.5,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
