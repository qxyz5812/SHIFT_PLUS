import 'dart:math' as math;

import 'package:flame/components.dart' hide World;
import 'package:flutter/painting.dart';

import '../game/config.dart';
import '../game/doc_game.dart';
import '../game/glyphs.dart';
import '../game/world.dart';

class PageComponent extends PositionComponent {
  PageComponent(this.docGame, this.palette, {this.snapCamera = true}) {
    _visual.setValues(
      docGame.cursorX * Config.cellSize.toDouble(),
      docGame.cursorY * Config.cellSize.toDouble(),
    );
    _cameraX = _desiredCamera();
  }

  final DocGame docGame;

  final bool snapCamera;

  Palette palette;

  final Map<String, TextPainter> _cache = {};
  final Vector2 _visual = Vector2.zero();

  double _cameraX = 0;

  final Paint _flashPaint = Paint();
  final Paint _ringPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final Paint _chasePaint = Paint();

  double get cameraX => _cameraX;

  void snapToCursor() {
    _visual.setValues(
      docGame.cursorX * Config.cellSize.toDouble(),
      docGame.cursorY * Config.cellSize.toDouble(),
    );
    _cameraX = _desiredCamera();
  }

  double get _viewCols => size.x <= 0 ? 0 : size.x / Config.cellSize.toDouble();

  double _desiredCamera() {
    if (_viewCols <= 0) {
      return 0;
    }
    final target = docGame.cursorX - _viewCols * Config.cameraAnchor;
    final maxScroll = math.max(0.0, docGame.world.width - _viewCols);
    return target.clamp(0.0, maxScroll).toDouble();
  }

  void setPalette(Palette next) {
    if (identical(palette, next)) {
      return;
    }
    palette = next;
    _cache.clear();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size.setValues(size.x, size.y);
    _cameraX = _desiredCamera();
  }

  @override
  void onMount() {
    super.onMount();
    final game = findGame();
    if (game != null) {
      size.setValues(game.size.x, game.size.y);
      _cameraX = _desiredCamera();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    final target = Vector2(
      docGame.cursorX * Config.cellSize.toDouble(),
      docGame.cursorY * Config.cellSize.toDouble(),
    );
    final diff = target - _visual;
    final maxStep = Config.cellSize / Config.moveDuration * dt;
    if (diff.length <= maxStep) {
      _visual.setFrom(target);
    } else {
      _visual.add(diff.normalized() * maxStep);
    }

    final blend = (Config.cameraLerp * dt).clamp(0.0, 1.0);
    _cameraX += (_desiredCamera() - _cameraX) * blend;
  }

  @override
  void render(Canvas canvas) {
    final cell = Config.cellSize.toDouble();
    final cameraPx = snapCamera
        ? (_cameraX * cell).roundToDouble()
        : _cameraX * cell;
    final shiftAmount = docGame.shiftVisual;

    final shake = _shakeOffset();
    canvas.save();
    if (shake != Offset.zero) {
      canvas.translate(shake.dx, shake.dy);
    }

    final base = palette.base;
    final hot = palette.hot;
    final hazard = palette.hazard;
    final bodyColor = _quantize(Color.lerp(base, hot, shiftAmount)!);
    final wallColor = _quantize(palette.dim);
    final bodySize = _quantizeSize(cell * 0.9 * (1.0 + 0.12 * shiftAmount));

    final phase = (docGame.elapsed * Config.hazardBlinkHz) % 1.0;
    final hazardColor = _quantize(
      phase < 0.5 ? hazard : _withAlpha(hazard, 0.3),
    );

    final top = (size.y - World.height * cell) / 2;

    final firstX = math.max(0, (_cameraX - 1).floor());
    final lastX = math.min(
      docGame.world.width - 1,
      (_cameraX + _viewCols + 1).ceil(),
    );

    for (var y = 0; y < World.height; y++) {
      final yOffset = top + y * cell;
      for (var x = firstX; x <= lastX; x++) {
        if (docGame.isDeleted(x)) {
          continue;
        }
        final char = docGame.shellAt(x, y);
        if (char == '@') {
          continue;
        }
        final xOffset = x * cell - cameraPx;
        if (char == '!') {
          final fuse = docGame.fuseProgressAt(x, y);
          final bombColor = _quantize(Color.lerp(hot, hazard, fuse)!);
          var bombJitter = 0.0;
          if (fuse > 0 &&
              (1.0 - fuse) * Config.bombFuse < Config.bombTrembleWindow) {
            bombJitter = (docGame.elapsed * 30).floor().isEven
                ? Config.bombTrembleOffset
                : -Config.bombTrembleOffset;
          }
          final painter = _painterFor('!', bombColor, bodySize);
          painter.paint(
            canvas,
            Offset(
              xOffset + (cell - painter.width) / 2 + bombJitter,
              yOffset + (cell - painter.height) / 2 + bombJitter,
            ),
          );
          continue;
        }
        final glyph = glyphs[char];
        final lethal =
            glyph != null &&
            (docGame.shift ? glyph.lethalUpper : glyph.lethalLower);
        final wall = glyph?.role == GlyphRole.wall;
        final painter = _painterFor(
          char,
          lethal ? hazardColor : (wall ? wallColor : bodyColor),
          bodySize,
        );
        painter.paint(
          canvas,
          Offset(
            xOffset + (cell - painter.width) / 2,
            yOffset + (cell - painter.height) / 2,
          ),
        );
      }
    }

    final lineScreenX = docGame.chaseX * cell - cameraPx;
    if (lineScreenX >= -1 && lineScreenX <= size.x + 1) {
      _chasePaint.color = hot;
      canvas.drawRect(
        Rect.fromLTWH(lineScreenX - 1, 0, 2, size.y),
        _chasePaint,
      );
      final cursor = cell * 0.45;
      canvas.drawRect(
        Rect.fromLTWH(
          lineScreenX - cursor / 2,
          size.y / 2 - cursor / 2,
          cursor,
          cursor,
        ),
        _chasePaint,
      );
    }

    final playerX = _visual.x - cameraPx;
    final playerY = top + _visual.y;

    if (docGame.invulnerable) {
      final flash = _withAlpha(hot, 0.10 + 0.22 * docGame.invulnVisual);
      _flashPaint.color = flash;
      canvas.drawRect(Rect.fromLTWH(playerX, playerY, cell, cell), _flashPaint);
    }

    final player = _painterFor('@', bodyColor, bodySize);
    player.paint(
      canvas,
      Offset(
        playerX + (cell - player.width) / 2,
        playerY + (cell - player.height) / 2,
      ),
    );

    if (docGame.shield) {
      _ringPaint.color = hot;
      canvas.drawCircle(
        Offset(playerX + cell / 2, playerY + cell / 2),
        cell * 0.46,
        _ringPaint,
      );
    }

    canvas.restore();
  }

  Offset _shakeOffset() {
    if (!docGame.chaseWarn) {
      return Offset.zero;
    }
    final t = docGame.elapsed * Config.chaseWarnShakeHz * math.pi * 2;
    final amp = Config.chaseWarnShakePx;
    return Offset(
      (math.sin(t) * amp).roundToDouble(),
      (math.cos(t * 1.3) * amp * 0.5).roundToDouble(),
    );
  }

  TextPainter _painterFor(String char, Color color, double fontSize) {
    final key = '$char|${color.toARGB32()}|${(fontSize * 20).round()}';
    return _cache.putIfAbsent(key, () {
      return TextPainter(
        text: TextSpan(
          text: char,
          style: TextStyle(
            fontFamily: 'VT323',
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    });
  }

  static double _quantizeSize(double value) => (value / 0.05).round() * 0.05;

  static Color _quantize(Color color) {
    final argb = color.toARGB32();
    final a = _q8((argb >> 24) & 0xff);
    final r = _q8((argb >> 16) & 0xff);
    final g = _q8((argb >> 8) & 0xff);
    final b = _q8(argb & 0xff);
    return Color((a << 24) | (r << 16) | (g << 8) | b);
  }

  static int _q8(int value) => (value * 15 / 255).round() * 255 ~/ 15;

  static Color _withAlpha(Color color, double alpha) {
    final argb = color.toARGB32();
    final a = (((argb >> 24) & 0xff) * alpha).round();
    return Color((a << 24) | (argb & 0x00ffffff));
  }
}
