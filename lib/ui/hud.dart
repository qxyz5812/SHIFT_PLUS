import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:flutter/painting.dart';

import '../game/config.dart';
import '../game/doc_game.dart';

class HudComponent extends PositionComponent {
  HudComponent(this.docGame, this.palette) : super(priority: 200) {
    _sectorNormal = _paint(Config.hudFontSize, palette.base);
    _sectorWarn = _paint(Config.hudFontSize, palette.hazard);
    _page = TextComponent(
      text: 'SECTOR 1',
      anchor: Anchor.topLeft,
      textRenderer: _sectorNormal,
    );
    _shift = _text(
      'HOLD SHIFT TO UPPERCASE',
      Config.uiFontSize,
      palette.base,
      Anchor.bottomLeft,
    );
    _shield = _text('', Config.uiFontSize, palette.hot, Anchor.bottomLeft);
    _modifier = _text(
      '',
      Config.uiSmallFontSize,
      palette.dim,
      Anchor.topCenter,
    );
    _debug = _text('', Config.uiSmallFontSize, palette.dim, Anchor.bottomRight);
    addAll([_page, _shift, _shield, _modifier, _debug]);
  }

  final DocGame docGame;
  final Palette palette;

  late final TextComponent _page;
  late final TextComponent _shift;
  late final TextComponent _shield;
  late final TextComponent _modifier;
  late final TextComponent _debug;

  late final TextPaint _sectorNormal;
  late final TextPaint _sectorWarn;

  double _fps = 60;

  static TextPaint _paint(double fontSize, Color color) {
    return TextPaint(
      style: TextStyle(
        fontFamily: 'VT323',
        fontWeight: FontWeight.bold,
        fontSize: fontSize,
        color: color,
      ),
    );
  }

  static TextComponent _text(
    String value,
    double fontSize,
    Color color,
    Anchor anchor,
  ) {
    return TextComponent(
      text: value,
      anchor: anchor,
      textRenderer: TextPaint(
        style: TextStyle(
          fontFamily: 'VT323',
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
          color: color,
        ),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (dt > 0) {
      final instant = 1 / dt;
      _fps += (instant - _fps) * Config.hudFpsSmoothing;
    }

    _setText(_page, 'SECTOR ${docGame.sector}');
    _setText(_shift, docGame.shift ? 'UPPERCASE' : 'HOLD SHIFT TO UPPERCASE');
    _setText(_shield, docGame.shield ? 'SHIELD' : '');
    final label = docGame.modifierLabel;
    _setText(_modifier, label.isEmpty ? '' : 'MOD $label');
    _debug.text = _debugText();

    final renderer = docGame.chaseWarn ? _sectorWarn : _sectorNormal;
    if (!identical(_page.textRenderer, renderer)) {
      _page.textRenderer = renderer;
    }
  }

  static void _setText(TextComponent component, String value) {
    if (component.text != value) {
      component.text = value;
    }
  }

  String _debugText() {
    if (!docGame.debugHud) {
      return '';
    }
    final fps = '  FPS ${_fps.round()}';
    if (docGame.chaseDelay > 0) {
      return 'BLK ${docGame.currentBlockId}  '
          'START IN ${docGame.chaseDelay.toStringAsFixed(1)}s  '
          'REP ${docGame.moveRepeatInterval.toStringAsFixed(2)}$fps';
    }
    final speed = docGame.chaseSpeed.toStringAsFixed(2);
    final lag = docGame.chaseLag.round();
    final cap = docGame.chaseMaxGap.round();
    final lead = docGame.chaseLead.round();
    final rep = docGame.moveRepeatInterval.toStringAsFixed(2);
    return 'BLK ${docGame.currentBlockId}  SPD $speed  LAG $lag  CAP $cap  '
        'LEAD $lead  SECTOR ${docGame.sector}  REP $rep$fps';
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size.setValues(size.x, size.y);
    _layout(size);
  }

  @override
  void onMount() {
    super.onMount();
    final game = findGame();
    if (game != null) {
      _layout(game.size);
    }
  }

  void _layout(Vector2 canvasSize) {
    final pad = Config.uiPadding;
    _page.position = Vector2(pad, pad);
    _modifier.position = Vector2(canvasSize.x / 2, pad);

    _shift.position = Vector2(pad, canvasSize.y - pad);
    _shield.position = Vector2(
      pad,
      canvasSize.y - pad - _shift.size.y - Config.uiLineGap,
    );
    _debug.position = Vector2(canvasSize.x - pad, canvasSize.y - pad);
  }
}
