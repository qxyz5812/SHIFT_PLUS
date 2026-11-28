import 'config.dart';

class ChaseTuning {
  const ChaseTuning({
    this.lead = 8.0,
    this.delay = 3.0,
    this.speedStart = 2.6,
    this.speedEnd = 4.6,
    this.gapStart = 24.0,
    this.gapEnd = 10.0,
    this.rampSectors = 20,
  });

  final double lead;

  final double delay;

  final double speedStart;

  final double speedEnd;

  final double gapStart;

  final double gapEnd;

  final int rampSectors;

  static const ChaseTuning defaults = ChaseTuning(
    lead: Config.chaseLeadStart,
    delay: Config.chaseStartDelay,
    speedStart: Config.chaseSpeedStart,
    speedEnd: Config.chaseSpeedEnd,
    gapStart: Config.chaseMaxGapStart,
    gapEnd: Config.chaseMaxGapEnd,
    rampSectors: Config.chaseRampSectors,
  );

  ChaseTuning copyWith({
    double? lead,
    double? delay,
    double? speedStart,
    double? speedEnd,
    double? gapStart,
    double? gapEnd,
    int? rampSectors,
  }) {
    return ChaseTuning(
      lead: lead ?? this.lead,
      delay: delay ?? this.delay,
      speedStart: speedStart ?? this.speedStart,
      speedEnd: speedEnd ?? this.speedEnd,
      gapStart: gapStart ?? this.gapStart,
      gapEnd: gapEnd ?? this.gapEnd,
      rampSectors: rampSectors ?? this.rampSectors,
    );
  }

  double _ramp(int sector) {
    if (rampSectors <= 0) {
      return 1.0;
    }
    return ((sector - 1) / rampSectors).clamp(0.0, 1.0);
  }

  double speedAt(int sector) {
    final t = _ramp(sector);
    return speedStart + (speedEnd - speedStart) * t;
  }

  double leadAt(int sector) => lead;

  double gapAt(int sector) {
    final t = _ramp(sector);
    return gapStart + (gapEnd - gapStart) * t;
  }
}
