import 'dart:math';

import '../services/sensor_service.dart';
import 'swing_metrics.dart';

class PhysicsCalculator {
  PhysicsCalculator({
    double massKg = 0.18,
    this.gravity = 9.80665,
    this.accelSmoothing = 0.2,
    this.swingAccelThreshold = 2.0,
    this.swingGyroThreshold = 2.5,
  }) : _massKg = massKg;

  final double gravity;
  final double accelSmoothing;
  final double swingAccelThreshold;
  final double swingGyroThreshold;

  double _massKg;
  double _smoothedAccel = 0.0;
  double _angleRad = 0.0;
  DateTime? _lastTimestamp;

  double get massKg => _massKg;

  set massKg(double value) {
    _massKg = value;
  }

  SwingMetrics update(SensorSnapshot snapshot) {
    final accel = snapshot.accelerometer;
    final gyro = snapshot.gyroscope;

    final accelMagnitude = _magnitude(accel.x, accel.y, accel.z);
    // Remove gravity to approximate linear acceleration from a swing.
    final linearAccel = (accelMagnitude - gravity).abs();
    // Smooth jitter for a stable real-time display.
    _smoothedAccel = _lowPass(_smoothedAccel, linearAccel, accelSmoothing);

    final gyroMagnitude = _magnitude(gyro.x, gyro.y, gyro.z);
    // Integrate angular velocity into a running rotation angle.
    _integrateRotation(snapshot.timestamp, gyroMagnitude);

    final force = _massKg * _smoothedAccel;
    final rotationDeg = _angleRad * 180 / pi;
    final isSwinging =
        _smoothedAccel >= swingAccelThreshold ||
        gyroMagnitude >= swingGyroThreshold;

    return SwingMetrics(
      acceleration: _smoothedAccel,
      force: force,
      rotationDeg: rotationDeg,
      isSwinging: isSwinging,
    );
  }

  void reset() {
    _smoothedAccel = 0.0;
    _angleRad = 0.0;
    _lastTimestamp = null;
  }

  double _magnitude(double x, double y, double z) {
    return sqrt((x * x) + (y * y) + (z * z));
  }

  double _lowPass(double current, double next, double alpha) {
    return (alpha * next) + ((1 - alpha) * current);
  }

  void _integrateRotation(DateTime timestamp, double gyroMagnitude) {
    final last = _lastTimestamp;
    _lastTimestamp = timestamp;

    if (last == null) {
      return;
    }

    final dtSeconds = timestamp.difference(last).inMicroseconds / 1000000;
    final clampedDt = dtSeconds.clamp(0.0, 0.2);
    _angleRad += gyroMagnitude * clampedDt;
  }
}
