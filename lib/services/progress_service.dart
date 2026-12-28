import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local progress and settings storage backed by shared_preferences.
class ProgressService {
  ProgressService._internal();
  static final ProgressService instance = ProgressService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    if (_prefs == null) {
      throw StateError('ProgressService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  static String progressKey(int packIndex, int gridIndex, int puzzleIndex) =>
      'progress_${packIndex}_${gridIndex}_${puzzleIndex}';

  static String boardKey(int packIndex, int gridIndex, int puzzleIndex) =>
      'board_${packIndex}_${gridIndex}_${puzzleIndex}';

  static const String settingsKey = 'consistency_settings';
  static const String totalWinsKey = 'consistency_total_wins';
  static const String reviewAskedKey = 'consistency_review_asked';

  Future<int> getTotalWins() async => _p.getInt(totalWinsKey) ?? 0;

  Future<int> incrementTotalWins() async {
    final next = (await getTotalWins()) + 1;
    await _p.setInt(totalWinsKey, next);
    return next;
  }

  Future<bool> getReviewAsked() async =>
      _p.getBool(reviewAskedKey) ?? false;

  Future<void> setReviewAsked(bool value) async =>
      _p.setBool(reviewAskedKey, value);

  Future<int> getProgress(int packIndex, int gridIndex, int puzzleIndex) async =>
      _p.getInt(progressKey(packIndex, gridIndex, puzzleIndex)) ?? 0;

  /// Every stored progress entry of a pack, keyed by "grid:puzzle".
  Future<Map<String, int>> packProgressEntries(int packIndex) async {
    final result = <String, int>{};
    final prefix = 'progress_${packIndex}_';
    for (final key in _p.getKeys()) {
      if (!key.startsWith(prefix)) continue;
      final rest = key.substring(prefix.length); // "grid_puzzle"
      final value = _p.getInt(key) ?? 0;
      result[rest.replaceFirst('_', ':')] = value;
    }
    return result;
  }

  /// Aggregated completion (0..100) of a whole pack.
  Future<int> packProgress(int packIndex, int totalPuzzles) async {
    if (totalPuzzles <= 0) return 0;
    final entries = await packProgressEntries(packIndex);
    if (entries.isEmpty) return 0;
    final sum = entries.values.fold<int>(0, (a, b) => a + b);
    return (sum / totalPuzzles).round().clamp(0, 100);
  }

  /// Aggregated completion (0..100) of one grid within a pack.
  Future<int> gridProgress(
    int packIndex,
    int gridIndex,
    int totalPuzzles,
  ) async {
    if (totalPuzzles <= 0) return 0;
    final prefix = '$gridIndex:';
    final entries = await packProgressEntries(packIndex);
    var sum = 0;
    var count = 0;
    entries.forEach((key, value) {
      if (key.startsWith(prefix)) {
        sum += value;
        count++;
      }
    });
    if (count == 0) return 0;
    return (sum / totalPuzzles).round().clamp(0, 100);
  }

  Future<void> setProgress(
    int packIndex,
    int gridIndex,
    int puzzleIndex,
    int completed,
  ) async {
    await _p.setInt(progressKey(packIndex, gridIndex, puzzleIndex), completed);
  }

  Future<String?> getBoard(
    int packIndex,
    int gridIndex,
    int puzzleIndex,
  ) async =>
      _p.getString(boardKey(packIndex, gridIndex, puzzleIndex));

  /// Decodes a stored board JSON string into a fully typed progress snapshot.
  ///
  /// `jsonDecode` yields nested `List<dynamic>`, so a plain `List.from` cast
  /// fails at runtime; each level is converted explicitly.
  static List<List<List<Map<String, dynamic>>>> decodeBoard(String json) {
    return (jsonDecode(json) as List)
        .map((row) => (row as List)
            .map((cell) => (cell as List).cast<Map<String, dynamic>>())
            .toList())
        .toList();
  }

  Future<void> removeBoard(
    int packIndex,
    int gridIndex,
    int puzzleIndex,
  ) async {
    await _p.remove(boardKey(packIndex, gridIndex, puzzleIndex));
  }

  Future<void> saveBoard(
    int packIndex,
    int gridIndex,
    int puzzleIndex,
    List<List<List<Map<String, dynamic>>>> progress,
  ) async {
    final completed = progress.isNotEmpty &&
            progress.expand((row) => row.expand((cell) => cell)).any(
              (item) => item['hidden'] == false,
            );
    if (!completed) {
      await _p.remove(boardKey(packIndex, gridIndex, puzzleIndex));
    } else {
      await _p.setString(
        boardKey(packIndex, gridIndex, puzzleIndex),
        jsonEncode(progress),
      );
    }
  }

  Map<String, dynamic> getSettings() {
    final raw = _p.getString(settingsKey);
    final decoded = raw == null ? <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
    return {
      'sounds': decoded['sounds'] as bool? ?? true,
      'badchoice': decoded['badchoice'] as bool? ?? true,
      'music': decoded['music'] as bool? ?? false,
      'language': decoded['language'] as String? ?? 'auto',
      'intro': decoded['intro'] as bool? ?? false,
    };
  }

  Future<void> saveSettings(Map<String, dynamic> settings) async {
    await _p.setString(settingsKey, jsonEncode(settings));
  }
}
