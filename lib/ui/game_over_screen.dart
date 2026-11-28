import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:flutter/painting.dart';

import '../game/config.dart';
import '../game/doc_game.dart';

class GameOverScreen extends PositionComponent {
  GameOverScreen(this.docGame, this.palette) : super(priority: 100) {
    final sector = docGame.sector;
    _title = _text(
      'GAME OVER',
      Config.titleFontSize,
      palette.hazard,
      Anchor.topCenter,
    );
    _sector = _text(
      'SECTOR $sector',
      Config.subtitleFontSize,
      palette.hot,
      Anchor.topCenter,
    );
    if (docGame.newBest) {
      _newBest = _text(
        'NEW BEST',
        Config.subtitleFontSize,
        palette.hot,
        Anchor.topCenter,
      );
    }
    _best = _text(
      'BEST ${docGame.bestSector}',
      Config.uiFontSize,
      palette.base,
      Anchor.topCenter,
    );
    final modifierLabel = docGame.modifierLabel;
    if (modifierLabel.isNotEmpty) {
      _modifier = _text(
        'MOD $modifierLabel',
        Config.uiFontSize,
        palette.dim,
        Anchor.topCenter,
      );
    }
    _retry = _text(
      'ENTER TO RETRY',
      Config.subtitleFontSize,
      palette.hot,
      Anchor.topCenter,
    );
    _title2 = _text(
      'ESC TO TITLE',
      Config.uiFontSize,
      palette.base,
      Anchor.topCenter,
    );

    addAll([
      _title,
      _sector,
      ?_newBest,
      _best,
      ?_modifier,
      _retry,
      _title2,
    ]);
  }

  final DocGame docGame;
  final Palette palette;

  late final TextComponent _title;
  late final TextComponent _sector;
  TextComponent? _newBest;
  late final TextComponent _best;
  TextComponent? _modifier;
  late final TextComponent _retry;
  late final TextComponent _title2;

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
    var y = canvasSize.y * 0.22;

    _title.position = Vector2(cx, y);
    y += _title.size.y + Config.uiLineGap * 2;
    _sector.position = Vector2(cx, y);
    y += _sector.size.y + Config.uiLineGap * 1.5;
    final newBest = _newBest;
    if (newBest != null) {
      newBest.position = Vector2(cx, y);
      y += newBest.size.y + Config.uiLineGap * 1.5;
    }
    _best.position = Vector2(cx, y);
    y += _best.size.y + Config.uiLineGap;
    final modifier = _modifier;
    if (modifier != null) {
      modifier.position = Vector2(cx, y);
      y += modifier.size.y + Config.uiLineGap;
    }
    y += Config.uiLineGap * 2;
    _retry.position = Vector2(cx, y);
    y += _retry.size.y + Config.uiLineGap * 1.5;
    _title2.position = Vector2(cx, y);
  }
}
