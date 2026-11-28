import 'chase_tuning.dart';
import 'config.dart';
import 'modifiers.dart';
import 'page_data.dart';

class BootOptions {
  const BootOptions({
    this.theme,
    this.seed,
    this.block,
    this.sector,
    this.chaseX,
    this.tutorial = false,
    this.debug = false,
    this.reset = false,
    this.mute = false,
    this.cameraSnap = true,
    this.modifier,
    this.chaseSpeedStart,
    this.chaseSpeedEnd,
    this.chaseGapStart,
    this.chaseGapEnd,
    this.chaseLead,
    this.chaseDelay,
    this.chaseRamp,
    this.moveDelay,
    this.moveRepeat,
  });

  final ThemeId? theme;
  final int? seed;

  final String? block;

  final int? sector;
  final double? chaseX;
  final bool tutorial;
  final bool debug;
  final bool reset;
  final bool mute;

  final bool cameraSnap;

  final String? modifier;

  final double? chaseSpeedStart;
  final double? chaseSpeedEnd;
  final double? chaseGapStart;
  final double? chaseGapEnd;
  final double? chaseLead;
  final double? chaseDelay;
  final int? chaseRamp;
  final double? moveDelay;
  final double? moveRepeat;

  static BootOptions parse(Map<String, String> q) {
    final blockRaw = q['block']?.trim();
    final block =
        (blockRaw != null &&
            blockRaw.isNotEmpty &&
            findSegment(blockRaw) != null)
        ? blockRaw
        : null;

    final sectorRaw = int.tryParse(q['sector'] ?? '');
    final sector = (block == null && sectorRaw != null && sectorRaw >= 1)
        ? sectorRaw
        : null;

    final speed = _pair(q['chaseSpeed']);
    final gap = _pair(q['chaseGap']);

    return BootOptions(
      theme: _theme(q['theme']),
      seed: int.tryParse(q['seed'] ?? ''),
      block: block,
      sector: sector,
      chaseX: double.tryParse(q['chase'] ?? ''),
      tutorial: q['tutorial'] == '1' && sector == null && block == null,
      debug: q['debug'] == '1',
      reset: q['reset'] == '1',
      mute: q['mute'] == '1',
      cameraSnap: q['cameraSnap'] != '0',
      modifier: _modifier(q['modifier']),
      chaseSpeedStart: speed?.$1,
      chaseSpeedEnd: speed?.$2,
      chaseGapStart: gap?.$1,
      chaseGapEnd: gap?.$2,
      chaseLead: double.tryParse(q['chaseLead'] ?? ''),
      chaseDelay: double.tryParse(q['chaseDelay'] ?? ''),
      chaseRamp: int.tryParse(q['chaseRamp'] ?? ''),
      moveDelay: double.tryParse(q['moveDelay'] ?? ''),
      moveRepeat: double.tryParse(q['moveRepeat'] ?? ''),
    );
  }

  ChaseTuning get chaseTuning {
    var tuning = ChaseTuning.defaults;
    final speedStart = chaseSpeedStart;
    final speedEnd = chaseSpeedEnd;
    if (speedStart != null && speedEnd != null) {
      tuning = tuning.copyWith(speedStart: speedStart, speedEnd: speedEnd);
    }
    final gapStart = chaseGapStart;
    final gapEnd = chaseGapEnd;
    if (gapStart != null && gapEnd != null) {
      tuning = tuning.copyWith(gapStart: gapStart, gapEnd: gapEnd);
    }
    final lead = chaseLead;
    if (lead != null) {
      tuning = tuning.copyWith(lead: lead);
    }
    final delay = chaseDelay;
    if (delay != null) {
      tuning = tuning.copyWith(delay: delay);
    }
    final ramp = chaseRamp;
    if (ramp != null) {
      tuning = tuning.copyWith(rampSectors: ramp);
    }
    return tuning;
  }

  static ThemeId? _theme(String? raw) {
    for (final id in ThemeId.values) {
      if (id.name == raw) {
        return id;
      }
    }
    return null;
  }

  static String? _modifier(String? raw) {
    if (raw == null) {
      return null;
    }
    if (raw == 'none') {
      return 'none';
    }
    for (final modifier in kModifierPool) {
      if (modifier.id == raw) {
        return raw;
      }
    }
    return null;
  }

  static (double, double)? _pair(String? raw) {
    if (raw == null) {
      return null;
    }
    final parts = raw.split(',');
    if (parts.length != 2) {
      return null;
    }
    final start = double.tryParse(parts[0].trim());
    final end = double.tryParse(parts[1].trim());
    if (start == null || end == null) {
      return null;
    }
    return (start, end);
  }
}
