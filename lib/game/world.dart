import 'config.dart';
import 'page_data.dart';

class WorldChunk {
  const WorldChunk({
    required this.startX,
    required this.width,
    required this.spawnX,
    required this.spawnY,
    required this.goalX,
    required this.goalY,
  });

  final int startX;
  final int width;
  final int spawnX;
  final int spawnY;
  final int goalX;
  final int goalY;

  int get endX => startX + width - 1;
}

class World {
  World() : _grid = List.generate(height, (_) => <String>[]);

  static const int height = 14;

  final List<List<String>> _grid;
  final List<WorldChunk> _chunks = [];

  int get width => _grid.first.length;

  List<WorldChunk> get chunks => List<WorldChunk>.unmodifiable(_chunks);

  bool get isEmpty => _chunks.isEmpty;

  int get chunkCount => _chunks.length;

  String charAt(int x, int y) {
    if (x < 0 || y < 0 || y >= height || x >= width) {
      return '#';
    }
    return _grid[y][x];
  }

  void set(int x, int y, String ch) {
    if (x < 0 || y < 0 || y >= height || x >= width) {
      return;
    }
    _grid[y][x] = ch;
  }

  int chunkIndexAt(int x) {
    if (_chunks.isEmpty) {
      return 0;
    }
    for (var i = _chunks.length - 1; i >= 0; i--) {
      if (x >= _chunks[i].startX) {
        return i;
      }
    }
    return 0;
  }

  int sectorAt(int x) {
    var sector = 1;
    for (final chunk in _chunks) {
      if (x > chunk.endX) {
        sector++;
      }
    }
    return sector;
  }

  WorldChunk appendBlock(Page block) {
    final isFirst = _chunks.isEmpty;
    final oldWidth = width;
    final blockStart = isFirst ? 0 : oldWidth + Config.connectorWidth;

    if (isFirst) {
      _extendTo(block.width);
    } else {
      final previous = _chunks.last;
      if (previous.goalX >= 0) {
        for (var x = previous.goalX + 1; x < oldWidth; x++) {
          if (charAt(x, previous.goalY) == '¶') {
            continue;
          }
          set(x, previous.goalY, '.');
        }
      }

      _extendTo(oldWidth + Config.connectorWidth + block.width);
      final exitY = previous.goalY >= 0 ? previous.goalY : previous.spawnY;
      _carveConnector(
        fromX: oldWidth,
        fromY: exitY,
        toX: blockStart - 1,
        toY: block.spawnY,
      );
    }

    for (var y = 0; y < block.height; y++) {
      for (var x = 0; x < block.width; x++) {
        set(blockStart + x, y, block.charAt(x, y));
      }
    }
    if (!isFirst) {
      for (var x = blockStart; x < blockStart + block.spawnX; x++) {
        set(x, block.spawnY, '.');
      }
    }
    set(blockStart + block.spawnX, block.spawnY, '.');

    var goalX = -1;
    var goalY = -1;
    for (var y = 0; y < block.height; y++) {
      for (var x = 0; x < block.width; x++) {
        if (block.charAt(x, y) == '¶') {
          goalX = blockStart + x;
          goalY = y;
        }
      }
    }

    final chunk = WorldChunk(
      startX: blockStart,
      width: block.width,
      spawnX: blockStart + block.spawnX,
      spawnY: block.spawnY,
      goalX: goalX,
      goalY: goalY,
    );
    _chunks.add(chunk);
    return chunk;
  }

  void _carveConnector({
    required int fromX,
    required int fromY,
    required int toX,
    required int toY,
  }) {
    final step = toY >= fromY ? 1 : -1;
    var y = fromY;
    while (y != toY) {
      set(fromX, y, '.');
      y += step;
    }
    set(fromX, toY, '.');
    for (var x = fromX; x <= toX; x++) {
      set(x, toY, '.');
    }
  }

  void _extendTo(int newWidth) {
    if (newWidth <= width) {
      return;
    }
    for (final row in _grid) {
      while (row.length < newWidth) {
        row.add('#');
      }
    }
  }
}
