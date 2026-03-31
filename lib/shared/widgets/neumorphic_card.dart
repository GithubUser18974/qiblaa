import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/services/prayer_tracker_service.dart';

/// Neumorphic prayer time card with optional gradient accent border.
class NeuPrayerCard extends StatelessWidget {
  final String prayerName;
  final String time;
  final IconData icon;
  final Color accentColor;
  final bool isActive;
  final bool isNext;
  final bool isPast;
  final PrayerStatus status;
  final bool notificationEnabled;
  final VoidCallback? onNotificationToggle;
  final ValueChanged<PrayerStatus>? onStatusChange;

  const NeuPrayerCard({
    super.key,
    required this.prayerName,
    required this.time,
    required this.icon,
    required this.accentColor,
    this.isActive = false,
    this.isNext = false,
    this.isPast = false,
    this.status = PrayerStatus.notYet,
    this.notificationEnabled = true,
    this.onNotificationToggle,
    this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    Widget cardChild = Row(
      children: [
        // Icon
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: isActive ? 0.2 : 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accentColor, size: 22),
        ),
        SizedBox(width: 14),

        // Prayer name & status
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    prayerName,
                    style: TextStyle(
                      color:
                          isActive || isNext
                              ? context.colors.textPrimary
                              : context.colors.textSecondary,
                      fontSize: 16,
                      fontWeight: isNext ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (status == PrayerStatus.prayed) ...[
                    SizedBox(width: 8),
                    Icon(
                      Icons.check_circle_rounded,
                      color: Colors.green,
                      size: 16,
                    ),
                  ],
                  if (status == PrayerStatus.missed) ...[
                    SizedBox(width: 8),
                    Icon(
                      Icons.cancel_rounded,
                      color: Colors.redAccent,
                      size: 16,
                    ),
                  ],
                ],
              ),
              if (isNext)
                Text(
                  'Coming up',
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),

        // Time
        Text(
          time,
          style: TextStyle(
            color: isNext ? context.colors.textPrimary : context.colors.textSecondary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),

        // Notification toggle
        if (onNotificationToggle != null) ...[
          SizedBox(width: 12),
          GestureDetector(
            onTap: onNotificationToggle,
            child: Icon(
              notificationEnabled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_outlined,
              color: notificationEnabled ? accentColor : context.colors.textDimmed,
              size: 20,
            ),
          ),
        ],
      ],
    );

    final container = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow:
            isNext
                ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.25),
                    blurRadius: 20,
                    spreadRadius: -4,
                  ),
                  ...context.colors.raised(depth: 4),
                ]
                : context.colors.raised(depth: 4),
        border: Border.all(
          color:
              isNext
                  ? accentColor.withValues(alpha: 0.6)
                  : context.colors.glassBorder,
          width: isNext ? 1.5 : 0.5,
        ),
      ),
      child: cardChild,
    );

    if (!isPast) return container;

    return Slidable(
      key: ValueKey(prayerName),
      startActionPane: ActionPane(
        motion: const StretchMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onStatusChange?.call(PrayerStatus.prayed),
            backgroundColor: context.colors.accentPrimary.withValues(alpha: 0.8),
            foregroundColor: Colors.white,
            icon: Icons.check_circle_outline_rounded,
            label: 'Prayed',
            borderRadius: BorderRadius.circular(16),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onStatusChange?.call(PrayerStatus.missed),
            backgroundColor: Colors.redAccent.withValues(alpha: 0.8),
            foregroundColor: Colors.white,
            icon: Icons.cancel_outlined,
            label: 'Missed',
            borderRadius: BorderRadius.circular(16),
          ),
        ],
      ),
      child: container,
    );
  }
}
