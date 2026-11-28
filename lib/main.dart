import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';

import 'game/game.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShiftPlusApp());
}

class ShiftPlusApp extends StatelessWidget {
  const ShiftPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: GameWidget(game: ShiftPlusGame()),
    );
  }
}
