import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../game/config.dart';

enum _Result {
  hazard,
  hole,
  solid,
  gate,
  bomb,
  push,
  dash,
  shield,
  openWall,
}

class _Row {
  const _Row(this.lower, this.upper, this.result, this.hint);
  final String lower;
  final String upper;
  final _Result result;

  final String hint;
}

const List<_Row> _rows = [
  _Row('a', 'A', _Result.hazard, 'DIE'),
  _Row('x', 'X', _Result.hole, 'PASS'),
  _Row('o', 'O', _Result.solid, 'BLOCK'),
  _Row('-', '=', _Result.gate, 'TELEPORT'),
  _Row('1', '!', _Result.bomb, 'BOMB (NEAR + HOLD 1.5S)'),
  _Row('n', 'N', _Result.push, 'PUSH UP-RIGHT'),
  _Row('s', 'S', _Result.dash, 'DASH'),
  _Row('u', 'U', _Result.shield, 'SHIELD'),
  _Row('t', 'T', _Result.openWall, 'OPEN WALL'),
];

class TutorialScreen extends PositionComponent {
  TutorialScreen({required this.palette}) : super(priority: 300);

  final Palette palette;

  late final Color _dimInk = Color.lerp(palette.dim, palette.base, 0.55)!;

  final Map<String, TextPainter> _cache = {};
  final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
  final Paint _fill = Paint()..style = PaintingStyle.fill;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size.setValues(size.x, size.y);
  }

  @override
  void onMount() {
    super.onMount();
    final game = findGame();
    if (game != null) {
      size.setValues(game.size.x, game.size.y);
    }
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x / 2;
    final rowH = Config.tutorialRowHeight;
    final totalH = _rows.length * rowH;
    final top = (size.y - totalH) / 2 + Config.tutorialRowHeight * 0.5;

    const glyphBox = 34.0;
    final lowerLeft = cx - 200;
    final arrowLeft = lowerLeft + glyphBox + 6;
    final arrowRight = arrowLeft + Config.tutorialArrowWidth;
    final upperLeft = arrowRight + 8;
    final resultX = cx + 40;
    final hintLeft = resultX + 78;

    _label(
      canvas,
      'TUTORIAL',
      _dimInk,
      Offset(cx, math.max(24, top - rowH * 1.6)),
    );
    final shiftCenter = (lowerLeft + 17 + upperLeft + 17) / 2;
    _label(
      canvas,
      'SHIFT',
      palette.hot,
      Offset(shiftCenter, top - rowH * 0.55),
    );

    for (var i = 0; i < _rows.length; i++) {
      final row = _rows[i];
      final y = top + i * rowH + rowH / 2;
      _glyph(canvas, row.lower, palette.base, Offset(lowerLeft + 17, y));
      _arrow(canvas, Offset(arrowLeft, y), Offset(arrowRight, y), palette.base);
      _glyph(canvas, row.upper, palette.hot, Offset(upperLeft + 17, y));
      _result(canvas, row.result, Offset(resultX + 22, y));
      _textLeft(
        canvas,
        row.hint,
        palette.base,
        Offset(hintLeft, y),
        Config.uiSmallFontSize,
      );
    }

    final controlsY = math.min(size.y - 54, top + totalH + 28);
    _label(canvas, 'H / ESC   BACK', palette.base, Offset(cx - 110, controlsY));
    _label(canvas, 'ENTER TO START', palette.hot, Offset(cx + 110, controlsY));
  }


  void _result(Canvas canvas, _Result kind, Offset c) {
    switch (kind) {
      case _Result.hazard:
        _frame(
          canvas,
          Rect.fromCenter(center: c, width: 30, height: 30),
          palette.hazard,
        );
        _glyph(canvas, 'A', palette.hazard, c, 22);
      case _Result.hole:
        _dashedFrame(
          canvas,
          Rect.fromCenter(center: c, width: 30, height: 30),
          _dimInk,
        );
        _glyph(canvas, '.', _dimInk, c, 20);
      case _Result.solid:
        _frame(
          canvas,
          Rect.fromCenter(center: c, width: 30, height: 30),
          palette.base,
        );
        _glyph(canvas, 'O', _dimInk, c, 20);
      case _Result.gate:
        final left = Offset(c.dx - 14, c.dy);
        final right = Offset(c.dx + 14, c.dy);
        _glyph(canvas, '=', palette.hot, left, 20);
        _glyph(canvas, '=', palette.hot, right, 20);
        _stroke
          ..color = _dimInk
          ..strokeWidth = 1.5;
        canvas.drawLine(
          Offset(c.dx - 5, c.dy),
          Offset(c.dx + 5, c.dy),
          _stroke,
        );
      case _Result.bomb:
        _bomb(canvas, c);
      case _Result.push:
        _glyph(canvas, 'N', palette.base, Offset(c.dx - 10, c.dy), 22);
        _arrow(
          canvas,
          Offset(c.dx - 2, c.dy + 6),
          Offset(c.dx + 14, c.dy - 10),
          palette.hot,
        );
      case _Result.dash:
        _glyph(canvas, 'S', palette.base, Offset(c.dx - 10, c.dy), 22);
        _arrow(
          canvas,
          Offset(c.dx - 2, c.dy),
          Offset(c.dx + 16, c.dy),
          palette.hot,
        );
      case _Result.shield:
        _glyph(canvas, 'U', palette.base, Offset(c.dx - 10, c.dy), 22);
        _stroke
          ..color = palette.hot
          ..strokeWidth = 2;
        canvas.drawCircle(Offset(c.dx + 10, c.dy), 8, _stroke);
      case _Result.openWall:
        _openFrame(
          canvas,
          Rect.fromCenter(center: c, width: 30, height: 30),
          palette.base,
        );
        _glyph(canvas, 'T', palette.base, c, 22);
    }
  }

  void _bomb(Canvas canvas, Offset c) {
    const cell = 9.0;
    const gap = 1.0;
    final step = cell + gap;
    final origin = Offset(
      c.dx - (cell * 3 + gap * 2) / 2,
      c.dy - (cell * 3 + gap * 2) / 2,
    );
    _fill.color = palette.base;
    for (var gy = 0; gy < 3; gy++) {
      for (var gx = 0; gx < 3; gx++) {
        if (gx == 1 && gy == 1) {
          continue;
        }
        canvas.drawRect(
          Rect.fromLTWH(
            origin.dx + gx * step,
            origin.dy + gy * step,
            cell,
            cell,
          ),
          _fill,
        );
      }
    }
    _fill.color = palette.bg;
    canvas.drawRect(
      Rect.fromCenter(center: c, width: cell + 2, height: cell + 2),
      _fill,
    );
    _glyph(canvas, '!', palette.hazard, c, 16);
  }


  void _glyph(
    Canvas canvas,
    String char,
    Color color,
    Offset center, [
    double fontSize = Config.tutorialGlyphSize,
  ]) {
    final painter = _painter(char, color, fontSize);
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  void _label(Canvas canvas, String text, Color color, Offset center) {
    final painter = _painter(text, color, Config.tutorialLabelSize);
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  void _textLeft(
    Canvas canvas,
    String text,
    Color color,
    Offset leftCenter,
    double fontSize,
  ) {
    final painter = _painter(text, color, fontSize);
    painter.paint(
      canvas,
      Offset(leftCenter.dx, leftCenter.dy - painter.height / 2),
    );
  }

  void _arrow(Canvas canvas, Offset from, Offset to, Color color) {
    _stroke
      ..color = color
      ..strokeWidth = 1.5;
    canvas.drawLine(from, to, _stroke);
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final len = math.max(1e-3, math.sqrt(dx * dx + dy * dy));
    final ux = dx / len;
    final uy = dy / len;
    const head = 7.0;
    const wing = 0.55;
    canvas.drawLine(
      to,
      Offset(
        to.dx - ux * head - uy * head * wing,
        to.dy - uy * head + ux * head * wing,
      ),
      _stroke,
    );
    canvas.drawLine(
      to,
      Offset(
        to.dx - ux * head + uy * head * wing,
        to.dy - uy * head - ux * head * wing,
      ),
      _stroke,
    );
  }

  void _frame(Canvas canvas, Rect rect, Color color) {
    _stroke
      ..color = color
      ..strokeWidth = 1.5;
    canvas.drawRect(rect, _stroke);
  }

  void _openFrame(Canvas canvas, Rect rect, Color color) {
    _stroke
      ..color = color
      ..strokeWidth = 1.5;
    final mid = rect.center.dy;
    canvas.drawLine(rect.topLeft, rect.topRight, _stroke);
    canvas.drawLine(rect.topLeft, rect.bottomLeft, _stroke);
    canvas.drawLine(rect.bottomLeft, rect.bottomRight, _stroke);
    canvas.drawLine(rect.topRight, Offset(rect.right, mid - 6), _stroke);
    canvas.drawLine(Offset(rect.right, mid + 6), rect.bottomRight, _stroke);
  }

  void _dashedFrame(Canvas canvas, Rect rect, Color color) {
    _stroke
      ..color = color
      ..strokeWidth = 1.5;
    _dashedLine(canvas, rect.topLeft, rect.topRight);
    _dashedLine(canvas, rect.topRight, rect.bottomRight);
    _dashedLine(canvas, rect.bottomRight, rect.bottomLeft);
    _dashedLine(canvas, rect.bottomLeft, rect.topLeft);
  }

  void _dashedLine(Canvas canvas, Offset a, Offset b) {
    const dash = 4.0;
    const gap = 3.0;
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len <= 0) {
      return;
    }
    final ux = dx / len;
    final uy = dy / len;
    var travelled = 0.0;
    while (travelled < len) {
      final end = math.min(travelled + dash, len);
      canvas.drawLine(
        Offset(a.dx + ux * travelled, a.dy + uy * travelled),
        Offset(a.dx + ux * end, a.dy + uy * end),
        _stroke,
      );
      travelled += dash + gap;
    }
  }

  TextPainter _painter(String text, Color color, double fontSize) {
    final key = '$text|${color.toARGB32()}|${fontSize.round()}';
    return _cache.putIfAbsent(key, () {
      return TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'VT323',
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    });
  }
}
