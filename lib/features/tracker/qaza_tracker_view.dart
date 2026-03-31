import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/providers/qaza_provider.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';

class QazaTrackerView extends ConsumerWidget {
  const QazaTrackerView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final qazaData = ref.watch(qazaProvider);
    final notifier = ref.read(qazaProvider.notifier);

    final qazaMappedNames = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha', 'Witr'];
    final qazaMappedColors = [
      context.colors.fajrColor,
      context.colors.dhuhrColor,
      context.colors.asrColor,
      context.colors.maghribColor,
      context.colors.ishaColor,
      context.colors.accentSecondary,
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      children: [
        NeuContainer(
          shape: NeuShape.raised,
          borderRadius: 20,
          depth: 4,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Qaza Make-up Tracker',
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Track the prayers you need to make up. Tap + to add missed prayers, and - when you have prayed them.',
                style: TextStyle(
                  color: context.colors.textSecondary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ...List.generate(6, (index) {
          final count = qazaData[index] ?? 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildQazaCard(
                context, index, qazaMappedNames[index], qazaMappedColors[index], count, notifier),
          );
        }),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildQazaCard(BuildContext context, int index, String name, Color color,
      int count, QazaNotifier notifier) {
    return NeuContainer(
      shape: NeuShape.flat,
      borderRadius: 16,
      depth: 3,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.access_time_filled,
              color: color,
              size: 22,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$count missed',
                  style: TextStyle(
                    color: count > 0 ? context.colors.error : context.colors.success,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _buildIconButton(
                context,
                Icons.check,
                context.colors.success,
                () => notifier.decrement(index),
                count == 0,
              ),
              const SizedBox(width: 12),
              _buildIconButton(
                context,
                Icons.add,
                context.colors.error,
                () => notifier.increment(index),
                false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(
    BuildContext context,
    IconData icon,
    Color color,
    VoidCallback onTap,
    bool disabled,
  ) {
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: NeuContainer(
        shape: disabled ? NeuShape.pressed : NeuShape.raised,
        borderRadius: 10,
        depth: disabled ? 1 : 3,
        padding: const EdgeInsets.all(10),
        color: disabled ? null : color.withValues(alpha: 0.2),
        child: Icon(icon, color: disabled ? context.colors.textDimmed : color, size: 20),
      ),
    );
  }
}
