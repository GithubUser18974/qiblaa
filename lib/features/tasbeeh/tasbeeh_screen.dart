import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/providers/tasbeeh_provider.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';

class TasbeehScreen extends ConsumerStatefulWidget {
  const TasbeehScreen({super.key});

  @override
  ConsumerState<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends ConsumerState<TasbeehScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onTap() {
    final state = ref.read(tasbeehProvider);
    final count = state.count + 1;

    // Haptic feedback logic
    if (count % 100 == 0) {
      HapticFeedback.heavyImpact();
    } else if (count % 33 == 0) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }

    ref.read(tasbeehProvider.notifier).increment();

    // Visual press animation
    _animController.forward().then((_) {
      if (mounted) _animController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tasbeehProvider);
    final progress =
        state.goal > 0 ? (state.count / state.goal).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tasbeeh',
                    style: TextStyle(
                      color: context.colors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.refresh_rounded,
                      color: context.colors.textDimmed,
                    ),
                    onPressed: () {
                      ref.read(tasbeehProvider.notifier).resetCount();
                      HapticFeedback.lightImpact();
                    },
                  ),
                ],
              ),
            ),

            // selected Dhikr Dropdown
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: NeuContainer(
                shape: NeuShape.raised,
                depth: 3,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.dhikrId,
                      dropdownColor: context.colors.surface,
                      isExpanded: true,
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: context.colors.accentPrimary,
                      ),
                      style: TextStyle(color: context.colors.textPrimary),
                      items:
                          kAvailableDhikr.map((d) {
                            return DropdownMenuItem(
                              value: d.id,
                              child: Text(
                                '${d.arabic}  •  ${d.translation}',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            );
                          }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(tasbeehProvider.notifier).setDhikr(val);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),

            const Spacer(),

            // Main Counter Button
            GestureDetector(
              onTap: _onTap,
              child: AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  );
                },
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.colors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.background.withValues(alpha: 0.5),
                        offset: const Offset(10, 10),
                        blurRadius: 20,
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.05),
                        offset: const Offset(-10, -10),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Progress Ring
                      SizedBox(
                        width: 260,
                        height: 260,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 8,
                          backgroundColor: context.colors.glassBorder,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            context.colors.accentPrimary,
                          ),
                        ),
                      ),
                      // Inner Shadow circle
                      Container(
                        width: 230,
                        height: 230,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.colors.background,
                          boxShadow: [
                            BoxShadow(
                              color: context.colors.background.withValues(
                                alpha: 0.5,
                              ),
                              offset: const Offset(4, 4),
                              blurRadius: 10,
                            ),
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.02),
                              offset: const Offset(-4, -4),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${state.count}',
                              style: TextStyle(
                                color: context.colors.textPrimary,
                                fontSize: 64,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Inter',
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Goal: ${state.goal}',
                              style: TextStyle(
                                color: context.colors.textDimmed,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Spacer(flex: 2),

            // Goal Editor
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _GoalChip(
                    label: '33',
                    isSelected: state.goal == 33,
                    onTap: () => ref.read(tasbeehProvider.notifier).setGoal(33),
                  ),
                  _GoalChip(
                    label: '99',
                    isSelected: state.goal == 99,
                    onTap: () => ref.read(tasbeehProvider.notifier).setGoal(99),
                  ),
                  _GoalChip(
                    label: '100',
                    isSelected: state.goal == 100,
                    onTap:
                        () => ref.read(tasbeehProvider.notifier).setGoal(100),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: NeuContainer(
        shape: isSelected ? NeuShape.pressed : NeuShape.raised,
        depth: 2,
        borderRadius: 20,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Text(
            label,
            style: TextStyle(
              color:
                  isSelected
                      ? context.colors.accentPrimary
                      : context.colors.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
