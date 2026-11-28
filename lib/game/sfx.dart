import 'dart:async';

import 'package:flame_audio/flame_audio.dart';

abstract final class Sfx {
  static bool muted = false;

  static bool ready = false;

  static bool _initStarted = false;

  static const String _titleTrack = 'music_title.wav';
  static const String _gameTrack = 'music_game.wav';
  static const double _titleVolume = 0.28;
  static const double _gameVolume = 0.30;

  static const List<String> _files = <String>[
    'sfx_move.wav',
    'sfx_shift_on.wav',
    'sfx_shift_off.wav',
    'sfx_bomb.wav',
    'sfx_death.wav',
    'sfx_shield.wav',
    'sfx_sector.wav',
    'sfx_ui_confirm.wav',
    'sfx_new_best.wav',
    'music_title.wav',
    'music_game.wav',
  ];

  static AudioPool? _movePool;

  static String? _track;
  static double _trackVolume = 1.0;

  static bool _unlocked = false;

  static bool get unlocked => _unlocked;

  static Future<void> init() async {
    if (_initStarted) {
      return;
    }
    _initStarted = true;
    try {
      _movePool = await FlameAudio.createPool('sfx_move.wav', maxPlayers: 2);
    } catch (_) {
      _movePool = null;
    }
    try {
      await FlameAudio.audioCache.loadAll(_files);
      ready = true;
    } catch (_) {
      return;
    }
  }

  static void move() {
    if (!_unlocked || muted) {
      return;
    }
    final pool = _movePool;
    if (pool == null) {
      return;
    }
    unawaited(
      _guard(() async {
        await pool.start(volume: 0.18);
      }),
    );
  }

  static void shiftDown() => _play('sfx_shift_on.wav', 0.35);

  static void shiftUp() => _play('sfx_shift_off.wav', 0.35);

  static void bomb() => _play('sfx_bomb.wav', 0.5);

  static void death() => _play('sfx_death.wav', 0.6);

  static void shield() => _play('sfx_shield.wav', 0.45);

  static void sector() => _play('sfx_sector.wav', 0.4);

  static void uiConfirm() => _play('sfx_ui_confirm.wav', 0.4);

  static void newBest() => _play('sfx_new_best.wav', 0.55);

  static void musicTitle() => _music(_titleTrack, _titleVolume);

  static void musicGame() => _music(_gameTrack, _gameVolume);

  static void stopMusic() {
    _track = null;
    if (!_unlocked) {
      return;
    }
    unawaited(
      _guard(() async {
        await FlameAudio.bgm.stop();
      }),
    );
  }

  static void setMuted(bool value) {
    if (muted == value) {
      return;
    }
    muted = value;
    if (!_unlocked) {
      return;
    }
    if (value) {
      unawaited(
        _guard(() async {
          await FlameAudio.bgm.stop();
        }),
      );
      return;
    }
    final track = _track;
    if (track != null) {
      _playMusic(track, _trackVolume);
    }
  }

  static void toggleMute() => setMuted(!muted);

  static void unlock() {
    if (_unlocked) {
      return;
    }
    _unlocked = true;
    unawaited(init());

    final track = _track;
    if (muted || track == null) {
      return;
    }
    unawaited(
      _guard(() async {
        if (FlameAudio.bgm.isPlaying) {
          await FlameAudio.bgm.resume();
        } else {
          await FlameAudio.bgm.play(track, volume: _trackVolume);
        }
      }),
    );
  }

  static void _music(String track, double volume) {
    final changed = _track != track;
    _track = track;
    _trackVolume = volume;
    if (!_unlocked || muted) {
      return;
    }
    if (!changed && FlameAudio.bgm.isPlaying) {
      return;
    }
    _playMusic(track, volume);
  }

  static void _playMusic(String track, double volume) {
    unawaited(
      _guard(() async {
        await FlameAudio.bgm.play(track, volume: volume);
      }),
    );
  }

  static void _play(String file, double volume) {
    if (!_unlocked || muted) {
      return;
    }
    unawaited(
      _guard(() async {
        await FlameAudio.play(file, volume: volume);
      }),
    );
  }

  static Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      return;
    }
  }
}
