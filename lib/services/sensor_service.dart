import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

class SensorSnapshot {
  SensorSnapshot({
    required this.accelerometer,
    required this.gyroscope,
    required this.timestamp,
  });

  final AccelerometerEvent accelerometer;
  final GyroscopeEvent gyroscope;
  final DateTime timestamp;
}

class SensorService {
  final StreamController<SensorSnapshot> _controller =
      StreamController<SensorSnapshot>.broadcast();

  StreamSubscription<AccelerometerEvent>? _accelerometerSub;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSub;

  AccelerometerEvent? _latestAccelerometer;
  GyroscopeEvent? _latestGyroscope;

  Stream<SensorSnapshot> get stream => _controller.stream;

  void start() {
    if (_accelerometerSub != null || _gyroscopeSub != null) {
      return;
    }

    _accelerometerSub = accelerometerEvents.listen((event) {
      _latestAccelerometer = event;
      _emitSnapshot();
    }, onError: _controller.addError);

    _gyroscopeSub = gyroscopeEvents.listen((event) {
      _latestGyroscope = event;
      _emitSnapshot();
    }, onError: _controller.addError);
  }

  Future<void> stop() async {
    await _accelerometerSub?.cancel();
    await _gyroscopeSub?.cancel();
    _accelerometerSub = null;
    _gyroscopeSub = null;
    _latestAccelerometer = null;
    _latestGyroscope = null;
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }

  void _emitSnapshot() {
    final accelerometer = _latestAccelerometer;
    final gyroscope = _latestGyroscope;

    // Emit only when both sensors have a fresh value.
    if (accelerometer == null || gyroscope == null) {
      return;
    }

    _controller.add(
      SensorSnapshot(
        accelerometer: accelerometer,
        gyroscope: gyroscope,
        timestamp: DateTime.now(),
      ),
    );
  }
}
