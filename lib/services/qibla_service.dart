import 'dart:async';

import 'package:flutter_compass/flutter_compass.dart';
import 'package:qibla/core/utils/angle_utils.dart';

/// Qibla heading data combining compass heading + qibla bearing.
class QiblaData {
  final double compassHeading; // Device heading from north (0-360)
  final double qiblaBearing; // Qibla from north (0-360)
  final double
  qiblaOffset; // Angle to rotate needle = qiblaBearing - compassHeading
  final double accuracy; // Compass accuracy (0-1)
  final bool isCalibrationNeeded;

  QiblaData({
    required this.compassHeading,
    required this.qiblaBearing,
    required this.qiblaOffset,
    required this.accuracy,
    this.isCalibrationNeeded = false,
  });

  /// Whether user is aligned with Qibla (within tolerance).
  bool get isAligned =>
      qiblaOffset.abs() <= 3.0 || (360 - qiblaOffset.abs()) <= 3.0;
}

/// Service for Qibla direction using magnetometer.
class QiblaService {
  StreamSubscription<CompassEvent>? _subscription;

  /// Calculate Qibla bearing from coordinates.
  double calculateQiblaBearing(double latitude, double longitude) {
    return AngleUtils.qiblaBearing(latitude, longitude);
  }

  /// Stream of QiblaData combining compass heading + Qibla bearing.
  Stream<QiblaData> qiblaStream(double latitude, double longitude) {
    final qiblaBearing = calculateQiblaBearing(latitude, longitude);

    return FlutterCompass.events!.map((event) {
      final heading = event.heading ?? 0.0;
      final accuracy = event.accuracy ?? 0.0;
      final offset = AngleUtils.normalize(qiblaBearing - heading);

      return QiblaData(
        compassHeading: AngleUtils.normalize(heading),
        qiblaBearing: qiblaBearing,
        qiblaOffset: offset > 180 ? offset - 360 : offset,
        accuracy: accuracy,
        isCalibrationNeeded: accuracy < 15 && accuracy > 0,
      );
    });
  }

  /// Check if compass sensor is available.
  static Future<bool> isCompassAvailable() async {
    final events = FlutterCompass.events;
    if (events == null) return false;
    try {
      final event = await events.first.timeout(const Duration(seconds: 2));
      return event.heading != null;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}
