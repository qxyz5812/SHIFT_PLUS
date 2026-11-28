import 'dart:math';

import 'page_data.dart';

class SegmentPicker {
  SegmentPicker({
    required int seed,
    required List<Segment> pool,
    this.t3WeightBonus = 0.0,
    this.tierFilter,
  }) : _random = Random(seed),
       _pools = _buildPools(pool, tierFilter);

  final Random _random;
  final Map<SegmentDifficulty, List<Segment>> _pools;

  final double t3WeightBonus;

  final SegmentTier? tierFilter;

  final Map<SegmentDifficulty, List<Segment>> _bags = {
    for (final difficulty in SegmentDifficulty.values) difficulty: <Segment>[],
  };

  Segment? _last;
  final List<SegmentDifficulty> _recent = [];

  final Set<String> _usedGroups = <String>{};

  static Map<SegmentDifficulty, List<Segment>> _buildPools(
    List<Segment> pool,
    SegmentTier? tierFilter,
  ) {
    final eligible = tierFilter == null
        ? pool
        : [
            for (final segment in pool)
              if (segment.tier == tierFilter) segment,
          ];
    return {
      for (final difficulty in SegmentDifficulty.values)
        difficulty: [
          for (final segment in eligible)
            if (segment.difficulty == difficulty) segment,
        ],
    };
  }

  void markUsedGroup(String? group) {
    if (group != null && group.isNotEmpty) {
      _usedGroups.add(group);
    }
  }

  Segment next(int pageIndex) {
    final difficulty = _pickDifficulty(pageIndex);
    final chosen = _draw(difficulty);
    if (chosen == null) {
      throw StateError('segment pool is empty');
    }
    _last = chosen;
    _recent.add(difficulty);
    if (_recent.length > 2) {
      _recent.removeAt(0);
    }
    return chosen;
  }

  SegmentDifficulty _pickDifficulty(int pageIndex) {
    final weights = <SegmentDifficulty, double>{};
    if (pageIndex < 3) {
      weights[SegmentDifficulty.easy] = 0.30;
      weights[SegmentDifficulty.medium] = 0.70;
      weights[SegmentDifficulty.hard] = 0.0;
    } else {
      final hardBonus = t3WeightBonus.clamp(0.0, 0.60);
      weights[SegmentDifficulty.easy] = 0.15;
      weights[SegmentDifficulty.medium] = 0.60 - hardBonus;
      weights[SegmentDifficulty.hard] = 0.25 + hardBonus;
    }

    final twoHardInARow =
        _recent.length == 2 &&
        _recent[0] == SegmentDifficulty.hard &&
        _recent[1] == SegmentDifficulty.hard;
    if (twoHardInARow) {
      weights[SegmentDifficulty.hard] = 0.0;
    }

    final options = [
      for (final difficulty in SegmentDifficulty.values)
        if ((weights[difficulty] ?? 0) > 0 && _pools[difficulty]!.isNotEmpty)
          difficulty,
    ];
    if (options.isEmpty) {
      final fallback = [
        for (final difficulty in SegmentDifficulty.values)
          if (_pools[difficulty]!.isNotEmpty) difficulty,
      ];
      if (fallback.isEmpty) {
        throw StateError('segment pool is empty');
      }
      return fallback[_random.nextInt(fallback.length)];
    }

    var total = 0.0;
    for (final difficulty in options) {
      total += weights[difficulty]!;
    }
    var roll = _random.nextDouble() * total;
    for (final difficulty in options) {
      roll -= weights[difficulty]!;
      if (roll < 0) {
        return difficulty;
      }
    }
    return options.last;
  }

  Segment? _draw(SegmentDifficulty difficulty) {
    final pool = _pools[difficulty]!;
    if (pool.isEmpty) {
      return null;
    }

    var candidates = [
      for (final segment in pool)
        if (_isUsable(segment)) segment,
    ];
    if (candidates.isEmpty) {
      candidates = pool;
    }

    final bag = _bags[difficulty]!;
    bag.removeWhere((segment) => !candidates.contains(segment));
    if (bag.isEmpty) {
      bag.addAll(candidates);
      bag.shuffle(_random);
    }
    var candidate = bag.removeLast();
    if (candidates.length > 1 && candidate == _last) {
      if (bag.isEmpty) {
        bag
          ..addAll(candidates.where((s) => s != _last))
          ..shuffle(_random);
      } else {
        bag.insert(0, candidate);
      }
      candidate = bag.removeLast();
    }
    final group = candidate.variantGroup;
    if (group != null) {
      _usedGroups.add(group);
    }
    return candidate;
  }

  bool _isUsable(Segment segment) {
    final group = segment.variantGroup;
    return group == null || !_usedGroups.contains(group);
  }
}
