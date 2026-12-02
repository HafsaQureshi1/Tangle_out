import 'package:shared_preferences/shared_preferences.dart';

import 'levels.dart';

/// Which levels are unlocked and how many stars each one earned.
class Progress {
  static Future<int> unlocked() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt('unlocked') ?? 1).clamp(1, kLevelCount);
  }

  static Future<Map<int, int>> stars() async {
    final prefs = await SharedPreferences.getInstance();
    final out = <int, int>{};
    for (final s in prefs.getStringList('stars') ?? const <String>[]) {
      final parts = s.split(':');
      if (parts.length == 2) out[int.parse(parts[0])] = int.parse(parts[1]);
    }
    return out;
  }

  /// Saves the result (keeping the best star count) and unlocks the next level.
  static Future<void> complete(int level, int earned) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await stars();
    if ((all[level] ?? 0) < earned) all[level] = earned;
    await prefs.setStringList('stars', [
      for (final e in all.entries) '${e.key}:${e.value}',
    ]);
    final next = (level + 1).clamp(1, kLevelCount);
    if (next > (prefs.getInt('unlocked') ?? 1)) {
      await prefs.setInt('unlocked', next);
    }
  }

  // ---- The level in progress, so closing the app doesn't lose it ----

  static const _runKey = 'run';

  /// Remembers the level being played and which ribbons are already out.
  static Future<void> saveRun(SavedRun run) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _runKey,
      '${run.level}|${run.mistakes}|${run.hints}|${run.cleared.join(',')}',
    );
  }

  /// The saved run for [level], or null if the saved one is another level.
  static Future<SavedRun?> loadRun(int level) async {
    final run = await savedRun();
    return run != null && run.level == level ? run : null;
  }

  static Future<SavedRun?> savedRun() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_runKey);
    if (raw == null) return null;
    try {
      final parts = raw.split('|');
      return SavedRun(
        level: int.parse(parts[0]),
        mistakes: int.parse(parts[1]),
        hints: int.parse(parts[2]),
        cleared: parts[3].isEmpty
            ? {}
            : parts[3].split(',').map(int.parse).toSet(),
      );
    } catch (_) {
      return null; // unreadable save: just start the level fresh
    }
  }

  static Future<void> clearRun() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_runKey);
  }
}

class SavedRun {
  SavedRun({
    required this.level,
    required this.mistakes,
    required this.hints,
    required this.cleared,
  });

  final int level;
  final int mistakes;
  final int hints;

  /// Indexes of ribbons already taken off the board.
  final Set<int> cleared;
}
