import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/text.dart';
import 'package:flutter/painting.dart';

import '../game/config.dart';

class TitleScreen extends PositionComponent with TapCallbacks {
  TitleScreen({
    required Palette palette,
    required this.primed,
    required this.onPrime,
  }) : super(priority: 100) {
    _title = _text(
      Config.gameTitle,
      Config.titleFontSize,
      palette.hot,
      Anchor.topCenter,
    );
    _subtitle = _text(
      'ENDLESS DOCUMENT',
      Config.subtitleFontSize,
      palette.base,
      Anchor.topCenter,
    );
    _tagline = _text(
      'HOLD SHIFT UPPERCASE THE WORLD',
      Config.uiFontSize,
      palette.hazard,
      Anchor.topCenter,
    );
    _start = _text(
      'ENTER TO START',
      Config.subtitleFontSize,
      palette.hot,
      Anchor.topCenter,
    );
    _helpMove = _text(
      'ARROWS / WASD   MOVE',
      Config.uiFontSize,
      palette.base,
      Anchor.topCenter,
    );
    _helpReset = _text(
      'R   RESTART RUN',
      Config.uiFontSize,
      palette.base,
      Anchor.topCenter,
    );
    _helpTutorial = _text(
      'H   TUTORIAL',
      Config.uiFontSize,
      palette.base,
      Anchor.topCenter,
    );
    _helpEsc = _text(
      'ESC   TITLE',
      Config.uiFontSize,
      palette.base,
      Anchor.topCenter,
    );
    _helpTheme = _text(
      'LEFT / RIGHT OR F1   SWITCH THEME',
      Config.uiFontSize,
      palette.base,
      Anchor.topCenter,
    );
    _themeName = _text(
      palette.name,
      Config.uiSmallFontSize,
      palette.base,
      Anchor.bottomCenter,
    );

    addAll([
      _title,
      _subtitle,
      _tagline,
      _start,
      _helpMove,
      _helpReset,
      _helpTutorial,
      _helpEsc,
      _helpTheme,
      _themeName,
    ]);
  }

  late final TextComponent _title;
  late final TextComponent _subtitle;
  late final TextComponent _tagline;
  late final TextComponent _start;
  late final TextComponent _helpMove;
  late final TextComponent _helpReset;
  late final TextComponent _helpTutorial;
  late final TextComponent _helpEsc;
  late final TextComponent _helpTheme;
  late final TextComponent _themeName;

  final bool primed;

  final void Function() onPrime;

  @override
  void onTapDown(TapDownEvent event) {
    onPrime();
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
    final cx = canvasSize.x / 2;
    var y = canvasSize.y * 0.14;

    _title.position = Vector2(cx, y);
    y += _title.size.y + Config.uiLineGap * 2.5;

    _subtitle.position = Vector2(cx, y);
    y += _subtitle.size.y + Config.uiLineGap * 1.5;

    _tagline.position = Vector2(cx, y);
    y += _tagline.size.y + Config.uiLineGap * 1.5;

    _start.position = Vector2(cx, y);
    y += _start.size.y + Config.uiLineGap * 2.5;

    _helpMove.position = Vector2(cx, y);
    y += _helpMove.size.y + Config.uiLineGap;
    _helpReset.position = Vector2(cx, y);
    y += _helpReset.size.y + Config.uiLineGap;
    _helpTutorial.position = Vector2(cx, y);
    y += _helpTutorial.size.y + Config.uiLineGap;
    _helpEsc.position = Vector2(cx, y);
    y += _helpEsc.size.y + Config.uiLineGap * 3;

    _helpTheme.position = Vector2(cx, y);
    _themeName.position = Vector2(cx, canvasSize.y - Config.uiPadding);
  }
}
