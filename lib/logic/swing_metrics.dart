class SwingMetrics {
  const SwingMetrics({
    required this.acceleration,
    required this.force,
    required this.rotationDeg,
    required this.isSwinging,
  });

  final double acceleration;
  final double force;
  final double rotationDeg;
  final bool isSwinging;

  factory SwingMetrics.zero() {
    return const SwingMetrics(
      acceleration: 0,
      force: 0,
      rotationDeg: 0,
      isSwinging: false,
    );
  }
}
