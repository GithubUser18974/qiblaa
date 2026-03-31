import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/core/utils/angle_utils.dart';
import 'package:qibla/providers/location_provider.dart';
import 'package:qibla/providers/qibla_provider.dart';
import 'package:qibla/services/qibla_service.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';

class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  double _displayHeading = 0;
  double _displayQiblaOffset = 0;
  double _targetHeading = 0;
  double _targetQiblaOffset = 0;
  bool _aligned = false;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    // Linear interpolation for smooth 60fps rendering (game-loop style)
    const smoothing = 0.12; // Lower = smoother, higher = more responsive
    _displayHeading = AngleUtils.lerpAngle(
      _displayHeading,
      _targetHeading,
      smoothing,
    );
    _displayQiblaOffset = _lerpDouble(
      _displayQiblaOffset,
      _targetQiblaOffset,
      smoothing,
    );

    // Check alignment for haptic
    _aligned = _targetQiblaOffset.abs() <= 3.0;
    if (_aligned && !_wasAligned) {
      HapticFeedback.mediumImpact();
    }
    _wasAligned = _aligned;

    setState(() {});
  }

  double _lerpDouble(double from, double to, double t) {
    return from + (to - from) * t;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = ref.watch(locationProvider);

    if (!loc.hasLocation) {
      return _buildNoLocation();
    }

    final qiblaAsync = ref.watch(
      qiblaStreamProvider((lat: loc.latitude!, lng: loc.longitude!)),
    );

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        bottom: false,
        child: qiblaAsync.when(
          data: (data) {
            // Update targets
            _targetHeading = data.compassHeading;
            _targetQiblaOffset = data.qiblaOffset;

            return _buildCompass(data, loc);
          },
          loading:
              () => Center(
                child: CircularProgressIndicator(
                  color: context.colors.accentPrimary,
                ),
              ),
          error: (e, _) => _buildError(e.toString()),
        ),
      ),
    );
  }

  Widget _buildCompass(QiblaData data, LocationState loc) {
    final size = MediaQuery.of(context).size;
    final compassSize = size.width * 0.82;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        children: [
          // Title
          Text(
            'Qibla Direction',
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            '${data.qiblaBearing.toStringAsFixed(1)}° from North',
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 24),

          // ─── Compass ───
          NeuContainer(
            shape: NeuShape.raised,
            borderRadius: compassSize / 2,
            depth: 8,
            padding: EdgeInsets.zero,
            width: compassSize,
            height: compassSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Compass dial — rotates opposite to heading
                Transform.rotate(
                  angle: -AngleUtils.toRadians(_displayHeading),
                  child: CustomPaint(
                    size: Size(compassSize - 24, compassSize - 24),
                    painter: _CompassDialPainter(context.colors),
                  ),
                ),

                // Qibla needle — points toward Qibla
                Transform.rotate(
                  angle: AngleUtils.toRadians(_displayQiblaOffset),
                  child: CustomPaint(
                    size: Size(compassSize - 60, compassSize - 60),
                    painter: _QiblaNeedlePainter(context.colors, isAligned: _aligned),
                  ),
                ),

                // Center dot
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient:
                        _aligned
                            ? context.colors.goldGradient
                            : context.colors.accentGradient,
                    boxShadow: [
                      BoxShadow(
                        color: (_aligned
                                ? context.colors.accentGold
                                : context.colors.accentPrimary)
                            .withValues(alpha: 0.5),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 24),

          // ─── Alignment Status ───
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              color:
                  _aligned
                      ? context.colors.accentGold.withValues(alpha: 0.12)
                      : context.colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    _aligned
                        ? context.colors.accentGold.withValues(alpha: 0.5)
                        : context.colors.glassBorder,
              ),
              boxShadow:
                  _aligned
                      ? [
                        BoxShadow(
                          color: context.colors.accentGold.withValues(alpha: 0.2),
                          blurRadius: 16,
                        ),
                      ]
                      : context.colors.raised(depth: 3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _aligned ? Icons.check_circle_rounded : Icons.explore_rounded,
                  color:
                      _aligned ? context.colors.accentGold : context.colors.accentPrimary,
                  size: 22,
                ),
                SizedBox(width: 10),
                Text(
                  _aligned
                      ? 'You are facing the Qibla!'
                      : 'Rotate to find Qibla',
                  style: TextStyle(
                    color:
                        _aligned
                            ? context.colors.accentGold
                            : context.colors.textSecondary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16),

          // Heading readout
          Text(
            '${_displayHeading.toStringAsFixed(0)}°',
            style: TextStyle(color: context.colors.textDimmed, fontSize: 13),
          ),

          // ─── Calibration Warning ───
          if (data.isCalibrationNeeded) ...[
            SizedBox(height: 16),
            NeuContainer(
              shape: NeuShape.flat,
              borderRadius: 14,
              color: context.colors.warning.withValues(alpha: 0.08),
              padding: EdgeInsets.all(14),
              customBorder: Border.all(
                color: context.colors.warning.withValues(alpha: 0.3),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: context.colors.warning,
                    size: 22,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Compass accuracy is low. Move your device in a figure-8 motion to calibrate.',
                      style: TextStyle(color: context.colors.warning, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoLocation() {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_off_rounded,
              color: context.colors.textDimmed,
              size: 48,
            ),
            SizedBox(height: 16),
            Text(
              'Location needed for Qibla',
              style: TextStyle(color: context.colors.textSecondary, fontSize: 16),
            ),
            SizedBox(height: 12),
            TextButton.icon(
              onPressed: () {
                ref.read(locationProvider.notifier).requestLocation();
              },
              icon: Icon(Icons.my_location_rounded),
              label: Text('Enable Location'),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.accentPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: context.colors.error, size: 48),
          SizedBox(height: 16),
          Text(
            'Compass Error',
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Custom Painters ───

class _CompassDialPainter extends CustomPainter {
  final AppPalette colors;
  _CompassDialPainter(this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer ring
    final ringPaint =
        Paint()
          ..color = colors.glassBorder
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, ringPaint);

    // Degree marks
    for (int i = 0; i < 360; i += 5) {
      final angle = AngleUtils.toRadians(i.toDouble());
      final isMajor = i % 30 == 0;
      final isCardinal = i % 90 == 0;
      final tickLength = isCardinal ? 18.0 : (isMajor ? 12.0 : 6.0);
      final tickWidth = isCardinal ? 2.0 : (isMajor ? 1.2 : 0.5);

      final outer = Offset(
        center.dx + (radius - 4) * math.cos(angle - math.pi / 2),
        center.dy + (radius - 4) * math.sin(angle - math.pi / 2),
      );
      final inner = Offset(
        center.dx + (radius - 4 - tickLength) * math.cos(angle - math.pi / 2),
        center.dy + (radius - 4 - tickLength) * math.sin(angle - math.pi / 2),
      );

      final tickPaint =
          Paint()
            ..color =
                isCardinal
                    ? colors.textPrimary
                    : isMajor
                    ? colors.textSecondary
                    : colors.textDimmed.withValues(alpha: 0.3)
            ..strokeWidth = tickWidth
            ..strokeCap = StrokeCap.round;

      canvas.drawLine(outer, inner, tickPaint);
    }

    // Cardinal letters
    final cardinals = ['N', 'E', 'S', 'W'];
    final cardinalColors = [
      colors.error, // N = red
      colors.textSecondary,
      colors.textSecondary,
      colors.textSecondary,
    ];

    for (int i = 0; i < 4; i++) {
      final angle = AngleUtils.toRadians(i * 90.0);
      final pos = Offset(
        center.dx + (radius - 34) * math.cos(angle - math.pi / 2),
        center.dy + (radius - 34) * math.sin(angle - math.pi / 2),
      );

      final tp = TextPainter(
        text: TextSpan(
          text: cardinals[i],
          style: TextStyle(
            color: cardinalColors[i],
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _QiblaNeedlePainter extends CustomPainter {
  final AppPalette colors;
  final bool isAligned;

  _QiblaNeedlePainter(this.colors, {this.isAligned = false});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final length = size.height / 2 - 20;

    // Needle pointing up (toward Qibla)
    final needlePaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors:
                isAligned
                    ? [
                      colors.accentGold,
                      colors.accentGold.withValues(alpha: 0.3),
                    ]
                    : [
                      colors.accentPrimary,
                      colors.accentPrimary.withValues(alpha: 0.2),
                    ],
          ).createShader(
            Rect.fromCenter(center: center, width: 20, height: length * 2),
          )
          ..style = PaintingStyle.fill;

    // Arrow needle
    final path =
        Path()
          ..moveTo(center.dx, center.dy - length) // tip
          ..lineTo(center.dx - 8, center.dy - 10) // left base
          ..lineTo(center.dx, center.dy) // center
          ..lineTo(center.dx + 8, center.dy - 10) // right base
          ..close();

    canvas.drawPath(path, needlePaint);

    // Kaaba icon at tip
    final kaabaPaint =
        Paint()
          ..color = isAligned ? colors.accentGold : colors.textPrimary;

    // Small square for Kaaba
    final kaabaSize = 10.0;
    final kaabaRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - length - 10),
      width: kaabaSize,
      height: kaabaSize,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(kaabaRect, const Radius.circular(2)),
      kaabaPaint,
    );

    // Opposite side tail
    final tailPaint =
        Paint()
          ..color = colors.textDimmed.withValues(alpha: 0.3)
          ..style = PaintingStyle.fill;

    final tailPath =
        Path()
          ..moveTo(center.dx, center.dy + length * 0.5)
          ..lineTo(center.dx - 4, center.dy + 10)
          ..lineTo(center.dx, center.dy)
          ..lineTo(center.dx + 4, center.dy + 10)
          ..close();

    canvas.drawPath(tailPath, tailPaint);
  }

  @override
  bool shouldRepaint(_QiblaNeedlePainter oldDelegate) =>
      oldDelegate.isAligned != isAligned;
}
