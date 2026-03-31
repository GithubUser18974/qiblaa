import 'package:flutter/material.dart';
import 'package:qibla/core/theme/app_theme.dart';

/// A neumorphic container with dual-shadow depth effect.
/// Supports raised, pressed, and flat shapes with optional gradient borders.
class NeuContainer extends StatelessWidget {
  final Widget child;
  final NeuShape shape;
  final double borderRadius;
  final Color? color;
  final Gradient? gradient;
  final double depth;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final Border? customBorder;

  const NeuContainer({
    super.key,
    required this.child,
    this.shape = NeuShape.raised,
    this.borderRadius = 20.0,
    this.color,
    this.gradient,
    this.depth = 6.0,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.customBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? context.colors.surface) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow:
            shape == NeuShape.raised
                ? context.colors.raised(depth: depth)
                : shape == NeuShape.pressed
                ? context.colors.pressed(depth: depth)
                : [],
        border:
            customBorder ??
            (shape == NeuShape.raised
                ? Border.all(color: context.colors.glassBorder, width: 0.5)
                : null),
      ),
      child: child,
    );
  }
}

/// A neumorphic container with a gradient accent border.
class NeuAccentContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double borderWidth;
  final Gradient? borderGradient;
  final EdgeInsetsGeometry? padding;

  const NeuAccentContainer({
    super.key,
    required this.child,
    this.borderRadius = 20.0,
    this.borderWidth = 1.5,
    this.borderGradient,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: borderGradient ?? context.colors.accentGradient,
        boxShadow: [
          BoxShadow(
            color: context.colors.accentPrimary.withValues(alpha: 0.2),
            blurRadius: 16,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Container(
        margin: EdgeInsets.all(borderWidth),
        padding: padding ?? EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(borderRadius - borderWidth),
        ),
        child: child,
      ),
    );
  }
}
