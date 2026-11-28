import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../components/background_layer.dart';
import '../components/fx_layer.dart';
import '../components/page_component.dart';
import '../ui/game_over_screen.dart';
import '../ui/hud.dart';
import '../ui/title_screen.dart';
import '../ui/tutorial_screen.dart';
import 'boot_options.dart';
import 'chase_tuning.dart';
import 'config.dart';
import 'doc_game.dart';
import 'modifiers.dart';
import 'move_repeat.dart';
import 'page_data.dart' as levels;
import 'records.dart';
import 'sfx.dart';

enum GamePhase { title, tutorial, playing, gameover }

class ShiftPlusGame extends FlameGame with KeyboardEvents {
  ShiftPlusGame() {
    docGame = DocGame(levels.Page.parse(levels.segments.first.lines));
  }

  late final DocGame docGame;

  final Records records = Records();

  GamePhase phase = GamePhase.title;
  ThemeId theme = ThemeId.amber;

  bool _audioPrimed = false;

  int? _fixedSeed;
  bool _forceModifier = false;
  RunModifier? _forcedModifier;
  ChaseTuning _chaseTuning = ChaseTuning.defaults;

  bool _cameraSnap = true;

  PageComponent? _pageComponent;
  FxLayer? _fxLayer;
  BackgroundLayer? _backgroundLayer;

  MoveRepeat _repeat = MoveRepeat(
    delay: Config.moveRepeatDelay,
    interval: Config.moveRepeatInterval,
  );

  final List<Component> _phaseComponents = [];
  bool _needsPhaseSync = true;

  Palette get palette => Config.palettes[theme]!;

  @override
  Future<void> onLoad() async {
    final options = BootOptions.parse(Uri.base.queryParameters);

    if (options.mute) {
      Sfx.setMuted(true);
    }

    if (options.theme != null) {
      theme = options.theme!;
    }

    _fixedSeed = options.seed;

    final modifierOverride = parseModifierOverride(options.modifier);
    _forceModifier = modifierOverride.forced;
    _forcedModifier = modifierOverride.modifier;

    _chaseTuning = options.chaseTuning;

    _cameraSnap = options.cameraSnap;

    docGame.debugHud = options.debug;

    if (options.moveDelay != null) {
      docGame.moveRepeatDelay = options.moveDelay!;
    }
    if (options.moveRepeat != null) {
      docGame.moveRepeatInterval = options.moveRepeat!;
    }
    _repeat = MoveRepeat(
      delay: docGame.moveRepeatDelay,
      interval: docGame.moveRepeatInterval,
    );

    if (options.reset) {
      await records.clear();
    }

    final saved = await records.load();
    docGame.bestSector = saved.bestSector;

    final block = options.block;
    if (block != null) {
      final started = docGame.startAtSegment(
        block,
        seed: _fixedSeed,
        chase: _chaseTuning,
        modifier: _forcedModifier,
        forceModifier: _forceModifier,
      );
      if (started) {
        phase = GamePhase.playing;
        _needsPhaseSync = true;
      }
    } else if (options.sector != null) {
      startCampaign();
      docGame.jumpToBlock(options.sector!, chase: _chaseTuning);
      phase = GamePhase.playing;
    }

    if (options.tutorial) {
      phase = GamePhase.tutorial;
    }

    if (options.chaseX != null) {
      docGame.chaseX = options.chaseX!;
    }

    final background = BackgroundLayer(palette);
    _backgroundLayer = background;
    add(background);

    _syncPhaseComponents();

    if (phase == GamePhase.playing) {
      Sfx.musicGame();
    } else {
      Sfx.musicTitle();
    }
  }

  static ({bool forced, RunModifier? modifier}) parseModifierOverride(
    String? raw,
  ) {
    if (raw == null) {
      return (forced: false, modifier: null);
    }
    if (raw == 'none') {
      return (forced: true, modifier: null);
    }
    for (final modifier in kModifierPool) {
      if (modifier.id == raw) {
        return (forced: true, modifier: modifier);
      }
    }
    return (forced: false, modifier: null);
  }

  @override
  Color backgroundColor() => palette.bg;

  @override
  void update(double dt) {
    if (phase == GamePhase.playing) {
      docGame.update(dt);

      final step = _repeat.tick(dt);
      if (step != null && docGame.tryMove(step.$1, step.$2)) {
        Sfx.move();
      }

      if (docGame.runOver) {
        phase = GamePhase.gameover;
        _needsPhaseSync = true;
        _repeat.clear();
        Sfx.death();
        if (docGame.newBest) {
          Sfx.newBest();
        }
        Sfx.stopMusic();
        unawaited(
          records.save(
            bestSector: docGame.bestSector,
          ),
        );
      }
    }

    _syncPhaseComponents();
    super.update(dt);
  }

  void _syncPhaseComponents() {
    if (!_needsPhaseSync) {
      return;
    }
    _needsPhaseSync = false;

    final reusablePage = phase == GamePhase.playing ? _pageComponent : null;
    final reusableFx = phase == GamePhase.playing ? _fxLayer : null;

    for (final component in _phaseComponents) {
      if (identical(component, reusablePage) ||
          identical(component, reusableFx)) {
        continue;
      }
      component.removeFromParent();
    }
    _phaseComponents.clear();
    _pageComponent = null;
    _fxLayer = null;

    switch (phase) {
      case GamePhase.title:
        final title = TitleScreen(
          palette: palette,
          primed: _audioPrimed,
          onPrime: _primeAudio,
        );
        _phaseComponents.add(title);
        add(title);
      case GamePhase.tutorial:
        final tutorial = TutorialScreen(palette: palette);
        _phaseComponents.add(tutorial);
        add(tutorial);
      case GamePhase.playing:
        final page =
            reusablePage ??
            PageComponent(docGame, palette, snapCamera: _cameraSnap);
        page.setPalette(palette);
        _pageComponent = page;
        if (reusablePage == null) {
          add(page);
        }
        _phaseComponents.add(page);

        final fx = reusableFx ?? FxLayer(docGame, palette);
        fx.setPalette(palette);
        _fxLayer = fx;
        if (reusableFx == null) {
          add(fx);
        }
        _phaseComponents.add(fx);

        final hud = HudComponent(docGame, palette);
        _phaseComponents.add(hud);
        add(hud);
      case GamePhase.gameover:
        final over = GameOverScreen(docGame, palette);
        _phaseComponents.add(over);
        add(over);
    }
  }


  void startCampaign({int? seed, ChaseTuning? chase}) {
    docGame.startCampaign(
      seed: seed ?? _fixedSeed,
      chase: chase ?? _chaseTuning,
      modifier: _forcedModifier,
      forceModifier: _forceModifier,
    );
    phase = GamePhase.playing;
    _needsPhaseSync = true;
    _repeat.clear();
    _pageComponent?.snapToCursor();
    Sfx.uiConfirm();
    Sfx.musicGame();
  }

  void _primeAudio() {
    if (_audioPrimed) {
      return;
    }
    _audioPrimed = true;
    Sfx.unlock();
    _needsPhaseSync = true;
  }

  void backToTitle() {
    phase = GamePhase.title;
    _needsPhaseSync = true;
    _repeat.clear();
    Sfx.musicTitle();
  }

  void openTutorial() {
    phase = GamePhase.tutorial;
    _needsPhaseSync = true;
    Sfx.musicTitle();
  }

  void cycleTheme() {
    theme = Config.nextTheme(theme);
    _backgroundLayer?.setPalette(palette);
    _needsPhaseSync = true;
  }


  static (int, int)? _directionFor(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      return (-1, 0);
    }
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.keyD) {
      return (1, 0);
    }
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      return (0, -1);
    }
    if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.keyS) {
      return (0, 1);
    }
    return null;
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    final key = event.logicalKey;

    if (event is KeyDownEvent && phase == GamePhase.title && !_audioPrimed) {
      if (key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.numpadEnter) {
        startCampaign();
        _primeAudio();
        return KeyEventResult.handled;
      }
      _primeAudio();
    }

    Sfx.unlock();

    if (event is KeyDownEvent && key == LogicalKeyboardKey.f1) {
      cycleTheme();
      return KeyEventResult.handled;
    }

    switch (phase) {
      case GamePhase.title:
        if (event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }
        if (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter) {
          startCampaign();
          return KeyEventResult.handled;
        }
        if (key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight) {
          cycleTheme();
          return KeyEventResult.handled;
        }
        if (key == LogicalKeyboardKey.keyH) {
          openTutorial();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;

      case GamePhase.tutorial:
        if (event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }
        if (key == LogicalKeyboardKey.keyH ||
            key == LogicalKeyboardKey.escape) {
          backToTitle();
          return KeyEventResult.handled;
        }
        if (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter ||
            key == LogicalKeyboardKey.space) {
          startCampaign();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;

      case GamePhase.playing:
        if (key == LogicalKeyboardKey.shiftLeft ||
            key == LogicalKeyboardKey.shiftRight) {
          if (event is KeyDownEvent) {
            docGame.setShift(true);
            Sfx.shiftDown();
          } else if (event is KeyUpEvent) {
            docGame.setShift(false);
            Sfx.shiftUp();
          }
          return KeyEventResult.handled;
        }

        final dir = _directionFor(key);
        if (dir != null) {
          if (event is KeyDownEvent) {
            if (docGame.tryMove(dir.$1, dir.$2)) {
              Sfx.move();
            }
            _repeat.press(dir.$1, dir.$2);
          } else if (event is KeyUpEvent) {
            _repeat.release(dir.$1, dir.$2);
          } else {
            return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        }

        if (event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }
        if (key == LogicalKeyboardKey.escape) {
          backToTitle();
          return KeyEventResult.handled;
        }
        if (key == LogicalKeyboardKey.keyR) {
          startCampaign();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;

      case GamePhase.gameover:
        if (event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }
        if (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter) {
          startCampaign();
          return KeyEventResult.handled;
        }
        if (key == LogicalKeyboardKey.escape) {
          backToTitle();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
    }
  }
}
