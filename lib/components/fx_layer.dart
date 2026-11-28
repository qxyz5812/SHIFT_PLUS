import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../game/config.dart';
import '../game/doc_game.dart';
import '../game/sfx.dart';

class FxLayer extends PositionComponent {
  FxLayer(this.docGame, this.palette) : super(priority: 100) {
    _prevShiftVisual = docGame.shiftVisual;
    _prevDeaths = docGame.deaths;
    _prevBombsExploded = docGame.bombsExploded;
    _prevSector = docGame.sector;
    _prevShield = docGame.shield;
  }

  final DocGame docGame;
  Palette palette;

  final Paint _scanlinePaint = Paint();
  final Paint _flashPaint = Paint();

  List<Rect> _scanlines = const [];

  late double _prevShiftVisual;
  late int _prevDeaths;
  late int _prevBombsExploded;

  double _shiftFlash = 0;
  double _deathFlash = 0;
  double _pageFlash = 0;

  late int _prevSector;

  late bool _prevShield;

  void setPalette(Palette next) {
    palette = next;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (docGame.sector != _prevSector) {
      _prevSector = docGame.sector;
      _pageFlash = Config.fxPageFlashDuration;
      Sfx.sector();
    }

    if (docGame.shield && !_prevShield) {
      Sfx.shield();
    }
    _prevShield = docGame.shield;

    final visual = docGame.shiftVisual;
    final rate = dt > 0 ? (visual - _prevShiftVisual) / dt : 0.0;
    if ((_prevShiftVisual <= 0.001 && rate > 0) ||
        (_prevShiftVisual >= 0.999 && rate < 0)) {
      _shiftFlash = Config.fxShiftFlashDuration;
    }
    _prevShiftVisual = visual;

    if (docGame.deaths > _prevDeaths) {
      _deathFlash = Config.fxDeathFlashDuration;
      Sfx.death();
    }
    _prevDeaths = docGame.deaths;

    if (docGame.bombsExploded > _prevBombsExploded) {
      Sfx.bomb();
    }
    _prevBombsExploded = docGame.bombsExploded;

    if (_shiftFlash > 0) {
      _shiftFlash = math.max(0, _shiftFlash - dt);
    }
    if (_deathFlash > 0) {
      _deathFlash = math.max(0, _deathFlash - dt);
    }
    if (_pageFlash > 0) {
      _pageFlash = math.max(0, _pageFlash - dt);
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size.setValues(size.x, size.y);
    _rebuildScanlines();
  }

  @override
  void onMount() {
    super.onMount();
    final game = findGame();
    if (game != null) {
      size.setValues(game.size.x, game.size.y);
    }
    _rebuildScanlines();
  }

  void _rebuildScanlines() {
    final rects = <Rect>[];
    for (var y = 0.0; y < size.y; y += Config.fxScanlineSpacing) {
      rects.add(Rect.fromLTWH(0, y, size.x, 1));
    }
    _scanlines = rects;
  }

  @override
  void render(Canvas canvas) {
    final scanlineColor = palette.bg.computeLuminance() > 0.5
        ? palette.base
        : palette.bg;
    final jitter = docGame.shift
        ? (math.sin(docGame.elapsed * Config.fxScanlineJitterHz * math.pi * 2) *
                  Config.fxScanlineJitter)
              .roundToDouble()
        : 0.0;
    _scanlinePaint.color = scanlineColor.withValues(
      alpha: Config.fxScanlineAlpha,
    );
    final shiftY = jitter != 0 ? jitter : 0.0;
    if (shiftY != 0) {
      canvas.save();
      canvas.translate(0, shiftY);
    }
    for (final rect in _scanlines) {
      canvas.drawRect(rect, _scanlinePaint);
    }
    if (shiftY != 0) {
      canvas.restore();
    }

    if (docGame.chaseIncoming) {
      final breath =
          0.5 +
          0.5 *
              math.sin(
                docGame.elapsed * Config.chaseIncomingBreathHz * math.pi * 2,
              );
      _flashPaint.color = palette.base.withValues(
        alpha: Config.chaseIncomingBarAlpha * (0.35 + 0.65 * breath),
      );
      canvas.drawRect(
        Rect.fromLTWH(0, 0, Config.chaseIncomingBarWidth, size.y),
        _flashPaint,
      );
    }

    if (docGame.chaseWarn) {
      final pulse =
          0.5 +
          0.5 *
              math.sin(
                docGame.elapsed * Config.fxWarnEdgePulseHz * math.pi * 2,
              );
      _flashPaint.color = palette.hazard.withValues(
        alpha: Config.fxWarnEdgeAlpha * (0.25 + 0.75 * pulse),
      );
      final edge = Config.fxWarnEdgeWidth;
      canvas.drawRect(Rect.fromLTWH(0, 0, size.x, edge), _flashPaint);
      canvas.drawRect(
        Rect.fromLTWH(0, size.y - edge, size.x, edge),
        _flashPaint,
      );
      canvas.drawRect(Rect.fromLTWH(0, 0, edge, size.y), _flashPaint);
      canvas.drawRect(
        Rect.fromLTWH(size.x - edge, 0, edge, size.y),
        _flashPaint,
      );
    }

    if (_pageFlash > 0) {
      final t = _pageFlash / Config.fxPageFlashDuration;
      _flashPaint.color = palette.hot.withValues(
        alpha: Config.fxPageFlashAlpha * t,
      );
      canvas.drawRect(Offset.zero & Size(size.x, size.y), _flashPaint);
    }

    if (_shiftFlash > 0) {
      final t = _shiftFlash / Config.fxShiftFlashDuration;
      _flashPaint.color = palette.hot.withValues(
        alpha: Config.fxShiftFlashAlpha * t,
      );
      canvas.drawRect(Offset.zero & Size(size.x, size.y), _flashPaint);
    }

    if (_deathFlash > 0) {
      final t = _deathFlash / Config.fxDeathFlashDuration;
      _flashPaint.color = palette.hazard.withValues(
        alpha: Config.fxDeathFlashAlpha * t,
      );
      canvas.drawRect(Offset.zero & Size(size.x, size.y), _flashPaint);
    }
  }
}
