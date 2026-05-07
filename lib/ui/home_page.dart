import 'dart:async';

import 'package:flutter/material.dart';

import '../logic/physics_calculator.dart';
import '../logic/swing_metrics.dart';
import '../services/sensor_service.dart';
import 'widgets/metric_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final SensorService _sensorService = SensorService();
  late final PhysicsCalculator _calculator;

  StreamSubscription<SensorSnapshot>? _subscription;

  SwingMetrics _metrics = SwingMetrics.zero();
  bool _isRunning = false;
  double _massKg = 0.18;

  @override
  void initState() {
    super.initState();
    _calculator = PhysicsCalculator(massKg: _massKg);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _sensorService.dispose();
    super.dispose();
  }

  void _toggleSwinging() {
    if (_isRunning) {
      _stopSensors();
    } else {
      _startSensors();
    }
  }

  void _startSensors() {
    _sensorService.start();
    _subscription = _sensorService.stream.listen(
      _handleSnapshot,
      onError: _handleError,
    );

    setState(() {
      _isRunning = true;
    });
  }

  void _stopSensors() {
    _subscription?.cancel();
    _subscription = null;
    _sensorService.stop();

    setState(() {
      _isRunning = false;
    });
  }

  void _resetMetrics() {
    _calculator.reset();
    setState(() {
      _metrics = SwingMetrics.zero();
    });
  }

  void _handleSnapshot(SensorSnapshot snapshot) {
    final metrics = _calculator.update(snapshot);
    if (!mounted) {
      return;
    }

    setState(() {
      _metrics = metrics;
    });
  }

  void _handleError(Object error) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Sensor error: $error')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tennis Racket Motion Simulator'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padHeight = (constraints.maxHeight * 0.42).clamp(
              constraints.maxWidth * 0.5,
              constraints.maxWidth * 0.9,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Live swing analytics',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isRunning ? 'Sensors active' : 'Sensors stopped',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      MetricCard(
                        label: 'Force',
                        value: _metrics.force.toStringAsFixed(2),
                        unit: 'N',
                        accentColor: accent,
                      ),
                      MetricCard(
                        label: 'Acceleration',
                        value: _metrics.acceleration.toStringAsFixed(2),
                        unit: 'm/s^2',
                        accentColor: accent,
                      ),
                      MetricCard(
                        label: 'Rotation',
                        value: _metrics.rotationDeg.toStringAsFixed(1),
                        unit: 'deg',
                        accentColor: accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(height: padHeight, child: _buildSwingPad(theme)),
                  const SizedBox(height: 16),
                  Text(
                    'Phone mass: ${_massKg.toStringAsFixed(2)} kg',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Slider(
                    value: _massKg,
                    min: 0.12,
                    max: 0.30,
                    divisions: 18,
                    label: '${_massKg.toStringAsFixed(2)} kg',
                    onChanged: (value) {
                      setState(() {
                        _massKg = value;
                        _calculator.massKg = value;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _toggleSwinging,
                          icon: Icon(
                            _isRunning ? Icons.pause : Icons.play_arrow,
                          ),
                          label: Text(
                            _isRunning ? 'Stop Swing' : 'Start Swing',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _resetMetrics,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSwingPad(ThemeData theme) {
    final isActive = _isRunning && _metrics.isSwinging;

    return LayoutBuilder(
      builder: (context, constraints) {
        final pulseSize = constraints.biggest.shortestSide * 0.6;

        return GestureDetector(
          onTap: _toggleSwinging,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primaryContainer,
                  theme.colorScheme.secondaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: isActive
                      ? theme.colorScheme.primary.withOpacity(0.35)
                      : Colors.black.withOpacity(0.08),
                  blurRadius: isActive ? 26 : 14,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: isActive ? 0.9 : 0.0,
                  child: Container(
                    width: pulseSize,
                    height: pulseSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primary.withOpacity(0.25),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.sports_tennis,
                          size: 52,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _isRunning ? 'Swinging' : 'Start Swing',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isRunning
                              ? 'Move the phone like a racket'
                              : 'Tap to enable sensors',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
