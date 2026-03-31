import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qibla/core/theme/app_theme.dart';

/// Custom neumorphic toggle switch with animated thumb and glow.
class NeuToggle extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? activeColor;
  final double width;
  final double height;

  const NeuToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.width = 56,
    this.height = 30,
  });

  @override
  State<NeuToggle> createState() => _NeuToggleState();
}

class _NeuToggleState extends State<NeuToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: widget.value ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(NeuToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (widget.value) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = widget.activeColor ?? context.colors.accentPrimary;
    final thumbSize = widget.height - 6;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onChanged(!widget.value);
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.height / 2),
              color: Color.lerp(context.colors.shadowDark, activeColor, t),
              boxShadow: [
                BoxShadow(
                  color: context.colors.shadowDark.withValues(alpha: 0.6),
                  offset: const Offset(2, 2),
                  blurRadius: 4,
                ),
                if (t > 0.5)
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.3 * t),
                    blurRadius: 12,
                    spreadRadius: -2,
                  ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 3 + (widget.width - thumbSize - 6) * t,
                  top: 3,
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colors.textPrimary,
                      boxShadow: [
                        BoxShadow(
                          color: context.colors.shadowDark.withValues(alpha: 0.5),
                          blurRadius: 4,
                          offset: const Offset(1, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
