import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../game/config.dart';

class BackgroundLayer extends PositionComponent {
  BackgroundLayer(this.palette) : super(priority: -1000);

  Palette palette;

  final Paint _paint = Paint();

  void setPalette(Palette next) {
    palette = next;
  }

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
    _paint.color = palette.bg;
    canvas.drawRect(Offset.zero & Size(size.x, size.y), _paint);
  }
}
