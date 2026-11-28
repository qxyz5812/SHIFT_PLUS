import 'dart:math';

import 'page_data.dart';

class RunTuning {
  const RunTuning({
    this.speedScale = 1.0,
    this.leadDelta = 0,
    this.maxGapDelta = 0,
    this.shieldEnabled = true,
    this.t3WeightBonus = 0.0,
    this.tierFilter,
  });

  final double speedScale;

  final int leadDelta;

  final int maxGapDelta;

  final bool shieldEnabled;

  final double t3WeightBonus;

  final SegmentTier? tierFilter;

  static const RunTuning defaults = RunTuning();

  RunTuning merged(RunModifier m) => RunTuning(
    speedScale: speedScale * m.speedScale,
    leadDelta: leadDelta + m.leadDelta,
    maxGapDelta: maxGapDelta + m.maxGapDelta,
    shieldEnabled: shieldEnabled && m.shieldEnabled,
    t3WeightBonus: t3WeightBonus + m.t3WeightBonus,
    tierFilter: m.tierFilter ?? tierFilter,
  );
}

class RunModifier {
  const RunModifier({
    required this.id,
    required this.label,
    this.enabled = true,
    this.speedScale = 1.0,
    this.leadDelta = 0,
    this.maxGapDelta = 0,
    this.shieldEnabled = true,
    this.t3WeightBonus = 0.0,
    this.tierFilter,
  });

  final String id;
  final String label;
  final bool enabled;
  final double speedScale;
  final int leadDelta;
  final int maxGapDelta;
  final bool shieldEnabled;
  final double t3WeightBonus;
  final SegmentTier? tierFilter;
}

const List<RunModifier> kModifierPool = [
  RunModifier(id: 'overclock', label: 'OVERCLOCK', speedScale: 1.10),
  RunModifier(id: 't3_bias', label: 'T3 BIAS', t3WeightBonus: 0.15),
  RunModifier(id: 't1_run', label: 'T1 RUN', tierFilter: SegmentTier.t1),
  RunModifier(id: 'closer', label: 'CLOSER', leadDelta: -2),
  RunModifier(id: 'leash', label: 'LEASH', maxGapDelta: -4),
  RunModifier(id: 'no_shield', label: 'NO SHIELD', shieldEnabled: false),
];

const double kNoModifierChance = 0.30;

const Map<String, int> kModifierWeights = {
  'overclock': 20,
  't3_bias': 20,
  'closer': 20,
  'leash': 15,
  'no_shield': 15,
  't1_run': 10,
};

const int kModifierSalt = 0x5bd1e995;

RunModifier? modifierForSeed(int seed) {
  final random = Random(seed ^ kModifierSalt);
  if (random.nextDouble() < kNoModifierChance) {
    return null;
  }
  var total = 0;
  for (final modifier in kModifierPool) {
    if (modifier.enabled) {
      total += kModifierWeights[modifier.id] ?? 0;
    }
  }
  if (total <= 0) {
    return null;
  }
  var roll = random.nextDouble() * total;
  for (final modifier in kModifierPool) {
    if (!modifier.enabled) {
      continue;
    }
    final weight = kModifierWeights[modifier.id] ?? 0;
    if (roll < weight) {
      return modifier;
    }
    roll -= weight;
  }
  return null;
}

RunTuning tuningForSeed(int seed) {
  final modifier = modifierForSeed(seed);
  if (modifier == null) {
    return RunTuning.defaults;
  }
  return RunTuning.defaults.merged(modifier);
}
