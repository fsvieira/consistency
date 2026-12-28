import 'package:flutter/widgets.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/services/progress_service.dart';
import 'package:consistency/services/puzzle_pack_service.dart';

class GameProvider extends ChangeNotifier {
  final PuzzlePackService _packService = PuzzlePackService();
  final ProgressService _progress = ProgressService.instance;

  PuzzlePack? _pack;
  Grid? _grid;
  Puzzle? _puzzle;
  Board? _board;

  int? _packIndex;
  int? _gridIndex;
  int? _puzzleIndex;

  bool _loading = false;
  String? _error;

  Map<String, dynamic> _settings = {'sounds': true, 'badchoice': true, 'music': false, 'language': 'auto', 'intro': false};

  PuzzlePack? get pack => _pack;
  Grid? get grid => _grid;
  Puzzle? get puzzle => _puzzle;
  Board? get board => _board;
  int? get packIndex => _packIndex;
  int? get gridIndex => _gridIndex;
  int? get puzzleIndex => _puzzleIndex;
  bool get loading => _loading;
  String? get error => _error;
  Map<String, dynamic> get settings => Map.unmodifiable(_settings);

  String get language => _settings['language'] as String? ?? 'auto';

  /// Locale for the app, or null in 'auto' mode so the platform locale decides.
  Locale? get effectiveLocale {
    final lang = language;
    if (lang == 'auto') return null;
    return Locale(lang);
  }

  Future<void> init() async {
    await _progress.init();
    _settings = _progress.getSettings();
    notifyListeners();
  }

  Future<void> loadPuzzle(int packIndex, int gridIndex, int puzzleIndex) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final pack = await _packService.loadPack(packIndex);
      final grid = pack.grids[gridIndex];
      final puzzle = grid.puzzles[puzzleIndex];

      final saved = await _progress.getBoard(
        packIndex, gridIndex, puzzleIndex,
      );
      var board = boardFromPuzzle(puzzle);
      if (saved != null) {
        try {
          board = boardFromProgress(puzzle, ProgressService.decodeBoard(saved));
        } catch (e) {
          // Corrupt or stale save: drop it and start fresh instead of
          // blocking the puzzle with an error.
          await _progress.removeBoard(packIndex, gridIndex, puzzleIndex);
          board = boardFromPuzzle(puzzle);
        }
      }

      _pack = pack;
      _grid = grid;
      _puzzle = puzzle;
      _board = board;
      _packIndex = packIndex;
      _gridIndex = gridIndex;
      _puzzleIndex = puzzleIndex;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setSetting(String key, bool value) {
    _settings[key] = value;
    _progress.saveSettings(_settings);
    notifyListeners();
  }

  void setLanguage(String value) {
    _settings['language'] = value;
    _progress.saveSettings(_settings);
    notifyListeners();
  }
}
