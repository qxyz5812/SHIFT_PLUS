import 'package:shared_preferences/shared_preferences.dart';

class RunRecords {
  const RunRecords({required this.bestSector});

  final int bestSector;
}

class Records {
  static const String bestSectorKey = 'best_sector';

  Future<RunRecords> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return RunRecords(bestSector: prefs.getInt(bestSectorKey) ?? 0);
    } catch (_) {
      return const RunRecords(bestSector: 0);
    }
  }

  Future<void> save({required int bestSector}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(bestSectorKey, bestSector);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(bestSectorKey);
  }
}
