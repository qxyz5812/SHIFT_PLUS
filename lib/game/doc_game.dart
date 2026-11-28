import 'dart:math' as math;

import 'chase_tuning.dart';
import 'config.dart';
import 'glyphs.dart';
import 'modifiers.dart';
import 'page_data.dart';
import 'segment_picker.dart';
import 'world.dart';

class DocGame {
  DocGame(Page page, {this.seedSource}) {
    world = World()..appendBlock(page);
    _segments.clear();
    _resetRunState();
    cursorX = page.spawnX;
    cursorY = page.spawnY;
    _pairAllGates();
    chaseX = cursorX - _lead;
  }

  DocGame.fromWorld(
    World world, {
    int? cursorX,
    int? cursorY,
    this.seedSource,
  }) {
    this.world = world;
    _segments.clear();
    _resetRunState();
    final first = world.chunks.first;
    this.cursorX = cursorX ?? first.spawnX;
    this.cursorY = cursorY ?? first.spawnY;
    _syncSector();
    _pairAllGates();
    chaseX = this.cursorX - _lead;
  }

  late World world;

  final int Function()? seedSource;

  int currentSeed = 0;

  RunModifier? activeModifier;

  String get modifierLabel => activeModifier?.label ?? '';

  late int cursorX;
  late int cursorY;
  bool shift = false;
  int deaths = 0;

  double chaseX = 0;

  double chaseDelay = 0;

  bool runOver = false;

  int bestSector = 1;

  bool newBest = false;

  SegmentPicker? _picker;

  RunTuning tuning = RunTuning.defaults;

  ChaseTuning chaseTuning = ChaseTuning.defaults;

  bool debugHud = false;

  double moveRepeatDelay = Config.moveRepeatDelay;
  double moveRepeatInterval = Config.moveRepeatInterval;

  final List<Segment> _segments = [];

  bool shield = false;

  double elapsed = 0;

  Map<int, int> _teleportPartner = {};

  static const int _gateStride = 100000;

  final Map<int, double> _bombFuses = {};

  int bombsExploded = 0;

  double _invuln = 0;

  double _shiftVisual = 0;

  double get shiftVisual => _shiftVisual;

  double fuseProgressAt(int x, int y) {
    final fuse = _bombFuses[_flat(x, y)] ?? 0.0;
    return (fuse / Config.bombFuse).clamp(0.0, 1.0);
  }

  double get fuseProgress {
    var max = 0.0;
    for (final fuse in _bombFuses.values) {
      if (fuse > max) {
        max = fuse;
      }
    }
    return (max / Config.bombFuse).clamp(0.0, 1.0);
  }

  bool get invulnerable => _invuln > 0;

  double get invulnVisual => (_invuln / Config.shieldInvuln).clamp(0.0, 1.0);

  int _maxSector = 1;

  final Set<int> _touchedGoals = {};

  int get sector => world.isEmpty ? 1 : _maxSector;

  double get _lead => chaseTuning.leadAt(sector) + tuning.leadDelta;

  double get _maxGap => chaseTuning.gapAt(sector) + tuning.maxGapDelta;

  double get chaseSpeed => chaseTuning.speedAt(sector) * tuning.speedScale;

  double get chaseLead => _lead;
  double get chaseMaxGap => _maxGap;

  double get chaseLag => cursorX - chaseX;

  void _syncSector() {
    if (world.isEmpty) {
      return;
    }
    if (world.charAt(cursorX, cursorY) != '¶') {
      return;
    }
    final index = world.chunkIndexAt(cursorX);
    _touchedGoals.add(index);
    final reached = index + 2;
    if (reached > _maxSector) {
      _maxSector = reached;
    }
  }

  Segment? get currentSegment {
    if (_segments.isEmpty) {
      return null;
    }
    final index = world.chunkIndexAt(cursorX);
    if (index >= _segments.length) {
      return _segments.last;
    }
    return _segments[index];
  }

  String get currentBlockId {
    final title = currentSegment?.title;
    if (title == null || title.isEmpty) {
      return '-';
    }
    return title.split(' ').first;
  }

  void startCampaign({
    int? seed,
    RunTuning? tuning,
    ChaseTuning? chase,
    RunModifier? modifier,
    bool forceModifier = false,
  }) {
    _prepareRun(
      seed: seed,
      tuning: tuning,
      chase: chase,
      modifier: modifier,
      forceModifier: forceModifier,
    );

    for (var i = 0; i < Config.prebuiltBlocks; i++) {
      _appendNextSegment();
    }
    _placeAtFirstSpawn();
  }

  bool startAtSegment(
    String id, {
    int? seed,
    RunTuning? tuning,
    ChaseTuning? chase,
    RunModifier? modifier,
    bool forceModifier = false,
  }) {
    final segment = findSegment(id);
    if (segment == null) {
      return false;
    }

    _prepareRun(
      seed: seed,
      tuning: tuning,
      chase: chase,
      modifier: modifier,
      forceModifier: forceModifier,
    );
    _picker?.markUsedGroup(segment.variantGroup);
    _appendSegment(segment);
    for (var i = 1; i < Config.prebuiltBlocks; i++) {
      _appendNextSegment();
    }
    _placeAtFirstSpawn();
    return true;
  }

  void _prepareRun({
    int? seed,
    RunTuning? tuning,
    ChaseTuning? chase,
    RunModifier? modifier,
    bool forceModifier = false,
  }) {
    final resolvedSeed =
        seed ??
        seedSource?.call() ??
        (DateTime.now().microsecondsSinceEpoch & 0x7fffffff);
    currentSeed = resolvedSeed;

    final chosen = forceModifier ? modifier : null;
    activeModifier = chosen;
    var runTuning = tuning ?? RunTuning.defaults;
    if (chosen != null) {
      runTuning = runTuning.merged(chosen);
    }
    this.tuning = runTuning;

    if (chase != null) {
      chaseTuning = chase;
    }
    _picker = SegmentPicker(
      seed: resolvedSeed,
      pool: segments,
      t3WeightBonus: runTuning.t3WeightBonus,
      tierFilter: runTuning.tierFilter,
    );
    _segments.clear();
    world = World();
    _resetRunState();
  }

  void _placeAtFirstSpawn() {
    final first = world.chunks.first;
    cursorX = first.spawnX;
    cursorY = first.spawnY;
    _touchedGoals.clear();
    _maxSector = 1;
    _syncSector();
    chaseX = cursorX - _lead;
    chaseDelay = chaseTuning.delay;
  }

  void _resetRunState() {
    shift = false;
    shield = false;
    _bombFuses.clear();
    _invuln = 0;
    _shiftVisual = 0;
    runOver = false;
    newBest = false;
    _teleportPartner = {};
  }

  Segment? appendNextBlock() {
    return _appendNextSegment();
  }

  Segment? _appendNextSegment() {
    final picker = _picker;
    if (picker == null) {
      return null;
    }
    final index = _segments.length;
    final segment = picker.next(index);
    _appendSegment(segment);
    return segment;
  }

  void _appendSegment(Segment segment) {
    final chunk = world.appendBlock(Page.parse(segment.lines));
    _segments.add(segment);
    _pairBlockGates(chunk);
    _pruneGates();
  }

  void jumpToBlock(int blockNumber, {ChaseTuning? chase}) {
    if (chase != null) {
      chaseTuning = chase;
    }
    final target = blockNumber < 1 ? 1 : blockNumber;
    while (world.chunkCount < target) {
      if (_appendNextSegment() == null) {
        break;
      }
    }
    if (world.isEmpty) {
      return;
    }
    final number = target.clamp(1, world.chunkCount);
    final chunk = world.chunks[number - 1];
    cursorX = chunk.spawnX;
    cursorY = chunk.spawnY;
    _touchedGoals.clear();
    _maxSector = number;
    _syncSector();
    chaseX = cursorX - _lead;
    chaseDelay = chaseTuning.delay;
  }

  void setShift(bool value) {
    if (!value) {
      _bombFuses.clear();
    }
    shift = value;
  }

  void update(double dt) {
    elapsed += dt;

    if (_invuln > 0) {
      _invuln -= dt;
      if (_invuln < 0) {
        _invuln = 0;
      }
    }

    _tickBombs(dt);

    _syncSector();

    if (!runOver) {
      if (chaseDelay > 0) {
        chaseDelay -= dt;
        if (chaseDelay < 0) {
          chaseDelay = 0;
        }
      } else {
        chaseX += chaseTuning.speedAt(sector) * tuning.speedScale * dt;
        chaseX = math.max(chaseX, cursorX - _maxGap);
        if (chaseX > cursorX) {
          _hitLethal(fromChase: true);
        }
      }
      if (!runOver && world.width - cursorX < Config.appendLookahead) {
        _appendNextSegment();
      }
    }

    final target = shift ? 1.0 : 0.0;
    final delta = target - _shiftVisual;
    final maxStep = dt / Config.shiftTransition;
    if (delta.abs() <= maxStep) {
      _shiftVisual = target;
    } else {
      _shiftVisual += delta.sign * maxStep;
    }
  }

  bool get chaseActive => !runOver;

  bool get chaseIncoming => chaseActive && chaseX < 0;

  bool get chaseWarn =>
      chaseActive && cursorX - chaseX <= Config.chaseWarnDistance;

  bool isDeleted(int x) => x < chaseX;

  String charAt(int x, int y) {
    if (x < 0 || y < 0 || x >= world.width || y >= World.height) {
      return '#';
    }
    if (isDeleted(x)) {
      return ' ';
    }
    return world.charAt(x, y);
  }

  static const Map<String, String> _upperForm = {'-': '=', '1': '!'};
  static const Map<String, String> _lowerForm = {'=': '-', '!': '1'};

  String shellAt(int x, int y) {
    final char = charAt(x, y);
    return shift
        ? (_upperForm[char] ?? char.toUpperCase())
        : (_lowerForm[char] ?? char.toLowerCase());
  }

  bool tryMove(int dx, int dy) {
    if (runOver) {
      return false;
    }
    if (dx == 0 && dy == 0) {
      return false;
    }

    final nx = cursorX + dx;
    final ny = cursorY + dy;
    final glyph = glyphs[shellAt(nx, ny)];
    if (glyph == null) {
      return false;
    }

    final lethal = shift ? glyph.lethalUpper : glyph.lethalLower;
    if (lethal) {
      _hitLethal();
      return false;
    }

    final passable = shift ? glyph.passableUpper : glyph.passableLower;
    if (!passable) {
      return false;
    }

    cursorX = nx;
    cursorY = ny;
    _enterCell(dx, dy);
    _syncSector();
    return true;
  }

  void _enterCell(int dx, int dy) {
    switch (glyphs[shellAt(cursorX, cursorY)]?.role) {
      case GlyphRole.teleport:
        final partner = _teleportPartner[_flat(cursorX, cursorY)];
        if (partner != null) {
          final px = _gateX(partner);
          final py = _gateY(partner);
          if (!isDeleted(px)) {
            cursorX = px;
            cursorY = py;
          }
        }
      case GlyphRole.push:
        _extraStep(1, -1);
      case GlyphRole.dash:
        _extraStep(dx, dy);
      case GlyphRole.shield:
        if (tuning.shieldEnabled) {
          shield = true;
          world.set(cursorX, cursorY, '.');
        }
      default:
        break;
    }
  }

  void _extraStep(int edx, int edy) {
    final nx = cursorX + edx;
    final ny = cursorY + edy;
    final glyph = glyphs[shellAt(nx, ny)];
    if (glyph == null) {
      return;
    }
    final passable = shift ? glyph.passableUpper : glyph.passableLower;
    if (!passable) {
      return;
    }
    cursorX = nx;
    cursorY = ny;
  }

  bool _hitLethal({bool fromChase = false}) {
    if (runOver) {
      return false;
    }
    if (shield) {
      shield = false;
      _invuln = Config.shieldInvuln;
      if (fromChase) {
        chaseX -= Config.chaseShieldRewind;
      }
      return false;
    }
    if (_invuln > 0) {
      return false;
    }
    _endRun();
    return true;
  }

  void _endRun() {
    deaths++;
    final reached = sector;
    newBest = reached > bestSector;
    if (newBest) {
      bestSector = reached;
    }
    runOver = true;
  }

  void _tickBombs(double dt) {
    if (runOver || !shift) {
      _bombFuses.clear();
      return;
    }

    final r = Config.bombArmRadius;
    for (var dy = -r; dy <= r; dy++) {
      for (var dx = -r; dx <= r; dx++) {
        final x = cursorX + dx;
        final y = cursorY + dy;
        final c = charAt(x, y);
        if (c == '1' || c == '!') {
          _bombFuses.putIfAbsent(_flat(x, y), () => 0.0);
        }
      }
    }

    final ready = <int>[];
    final stale = <int>[];
    _bombFuses.forEach((key, value) {
      final x = _gateX(key);
      final y = _gateY(key);
      final c = charAt(x, y);
      if (c != '1' && c != '!') {
        stale.add(key);
        return;
      }
      final next = value + dt;
      if (next >= Config.bombFuse) {
        ready.add(key);
      } else {
        _bombFuses[key] = next;
      }
    });
    for (final key in stale) {
      _bombFuses.remove(key);
    }
    for (final key in ready) {
      _bombFuses.remove(key);
      bombsExploded++;
      _explodeAt(_gateX(key), _gateY(key));
    }
  }

  void _explodeAt(int bx, int by) {
    final radius = Config.bombRadius;
    var hitPlayer = false;
    for (var dy = -radius; dy <= radius; dy++) {
      for (var dx = -radius; dx <= radius; dx++) {
        final x = bx + dx;
        final y = by + dy;
        if (x < 0 || y < 0 || x >= world.width || y >= World.height) {
          continue;
        }
        if (world.charAt(x, y) == '¶') {
          continue;
        }
        if (world.charAt(x, y) == '-') {
          final index = _flat(x, y);
          final partner = _teleportPartner.remove(index);
          if (partner != null) {
            _teleportPartner.remove(partner);
          }
        }
        world.set(x, y, '.');
        if (x == cursorX && y == cursorY) {
          hitPlayer = true;
        }
      }
    }

    if (hitPlayer) {
      _hitLethal();
    }
  }


  static int _flat(int x, int y) => y * _gateStride + x;

  static int _gateX(int key) => key % _gateStride;

  static int _gateY(int key) => key ~/ _gateStride;

  void _pairAllGates() {
    _teleportPartner = {};
    for (final chunk in world.chunks) {
      _pairBlockGates(chunk);
    }
  }

  void _pruneGates() {
    final dead = <int>[];
    _teleportPartner.forEach((key, partner) {
      if (world.charAt(_gateX(key), _gateY(key)) != '-' ||
          world.charAt(_gateX(partner), _gateY(partner)) != '-') {
        dead.add(key);
      }
    });
    for (final key in dead) {
      final partner = _teleportPartner.remove(key);
      if (partner != null) {
        _teleportPartner.remove(partner);
      }
    }
  }

  void _pairBlockGates(WorldChunk chunk) {
    final gates = <int>[];
    for (var y = 0; y < World.height; y++) {
      for (var x = chunk.startX; x <= chunk.endX; x++) {
        if (world.charAt(x, y) == '-') {
          gates.add(_flat(x, y));
        }
      }
    }
    for (var i = 0; i + 1 < gates.length; i += 2) {
      _teleportPartner[gates[i]] = gates[i + 1];
      _teleportPartner[gates[i + 1]] = gates[i];
    }
  }
}
