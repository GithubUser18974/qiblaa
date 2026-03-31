import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qibla/core/theme/app_theme.dart';

/// Animated neumorphic button with press-in depth effect.
class NeuButton extends StatefulWidget {
  final String? text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isFullWidth;
  final double borderRadius;
  final Gradient? gradient;
  final Color? color;
  final double height;
  final bool isLoading;
  final Widget? child;

  const NeuButton({
    super.key,
    this.text,
    this.icon,
    this.onPressed,
    this.isFullWidth = false,
    this.borderRadius = 16.0,
    this.gradient,
    this.color,
    this.height = 52,
    this.isLoading = false,
    this.child,
  });

  @override
  State<NeuButton> createState() => _NeuButtonState();
}

class _NeuButtonState extends State<NeuButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _depthAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _depthAnimation = Tween<double>(
      begin: 6.0,
      end: 2.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.onPressed != null) {
      _controller.forward();
      HapticFeedback.lightImpact();
    }
  }

  void _onTapUp(TapUpDetails _) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = widget.gradient ?? context.colors.accentGradient;

    return AnimatedBuilder(
      animation: _depthAnimation,
      builder: (context, child) {
        return GestureDetector(
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          onTap: widget.isLoading ? null : widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: widget.isFullWidth ? double.infinity : null,
            height: widget.height,
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              gradient: widget.onPressed != null ? gradient : null,
              color:
                  widget.onPressed != null
                      ? null
                      : context.colors.textDimmed.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(widget.borderRadius),
              boxShadow:
                  widget.onPressed != null
                      ? [
                        BoxShadow(
                          color: context.colors.accentPrimary.withValues(alpha: 0.3),
                          blurRadius: _depthAnimation.value * 2,
                          spreadRadius: -2,
                          offset: Offset(0, _depthAnimation.value),
                        ),
                        BoxShadow(
                          color: context.colors.shadowDark,
                          blurRadius: _depthAnimation.value * 2,
                          offset: Offset(
                            _depthAnimation.value,
                            _depthAnimation.value,
                          ),
                        ),
                      ]
                      : [],
            ),
            child: Center(
              child:
                  widget.isLoading
                      ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            context.colors.textPrimary,
                          ),
                        ),
                      )
                      : widget.child ??
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.icon != null) ...[
                                Icon(
                                  widget.icon,
                                  color: context.colors.background,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                              ],
                              if (widget.text != null)
                                Text(
                                  widget.text!,
                                  style: TextStyle(
                                    color: context.colors.background,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
            ),
          ),
        );
      },
    );
  }
}

/// Small icon-only neumorphic button.
class NeuIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color? iconColor;

  const NeuIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 48,
    this.iconColor,
  });

  @override
  State<NeuIconButton> createState() => _NeuIconButtonState();
}

class _NeuIconButtonState extends State<NeuIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: widget.size,
        height: widget.size,
        decoration: context.colors.container(
          shape: _pressed ? NeuShape.pressed : NeuShape.raised,
          borderRadius: widget.size / 2,
          depth: _pressed ? 3 : 5,
        ),
        child: Center(
          child: Icon(
            widget.icon,
            color: widget.iconColor ?? context.colors.textSecondary,
            size: widget.size * 0.45,
          ),
        ),
      ),
    );
  }
}
