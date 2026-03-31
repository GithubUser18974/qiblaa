import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qibla/core/theme/app_theme.dart';

/// Floating neumorphic bottom navigation bar.
class NeuBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const NeuBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    _NavItem(icon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.access_time_rounded, label: 'Prayer'),
    _NavItem(icon: Icons.explore_rounded, label: 'Qibla'),
    _NavItem(icon: Icons.settings_rounded, label: 'Settings'),
    _NavItem(icon: Icons.fingerprint_rounded, label: 'Tasbeeh'),
    _NavItem(icon: Icons.menu_book_rounded, label: 'Duas'),
    _NavItem(icon: Icons.insert_chart_outlined_rounded, label: 'Tracker'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(12, 0, 12, 24),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadowDark,
            offset: Offset(0, 8),
            blurRadius: 24,
            spreadRadius: -4,
          ),
          BoxShadow(
            color: context.colors.shadowLight.withValues(alpha: 0.5),
            offset: const Offset(0, -2),
            blurRadius: 12,
          ),
        ],
        border: Border.all(color: context.colors.glassBorder, width: 0.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_items.length, (i) {
          final item = _items[i];
          final isActive = currentIndex == i;
          return _NavBarItem(
            icon: item.icon,
            label: item.label,
            isActive: isActive,
            onTap: () {
              HapticFeedback.selectionClick();
              onTap(i);
            },
          );
        }),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 14 : 10,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color:
              isActive
                  ? context.colors.accentPrimary.withValues(alpha: 0.12)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? context.colors.accentPrimary : context.colors.textDimmed,
              size: 22,
            ),
            if (isActive) ...[
              SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: context.colors.accentPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
