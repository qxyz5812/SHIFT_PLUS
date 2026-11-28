class MoveRepeat {
  MoveRepeat({required this.delay, required this.interval});

  final double delay;

  final double interval;

  final List<(int, int)> _held = [];

  double _timer = 0;

  void press(int dx, int dy) {
    _held.removeWhere((d) => d.$1 == dx && d.$2 == dy);
    _held.add((dx, dy));
    _timer = delay;
  }

  void release(int dx, int dy) {
    final wasCurrent = _held.isNotEmpty && _held.last == (dx, dy);
    _held.removeWhere((d) => d.$1 == dx && d.$2 == dy);
    if (wasCurrent && _held.isNotEmpty) {
      _timer = interval;
    }
  }

  void clear() {
    _held.clear();
    _timer = 0;
  }

  (int, int)? tick(double dt) {
    if (_held.isEmpty) {
      return null;
    }
    _timer -= dt;
    if (_timer <= 0) {
      _timer = interval;
      return _held.last;
    }
    return null;
  }
}
