import 'dart:convert';

import 'package:flutter/foundation.dart';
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

  Map<String, bool> _settings = {'sounds': true, 'badchoice': true, 'music': false};

  PuzzlePack? get pack => _pack;
  Grid? get grid => _grid;
  Puzzle? get puzzle => _puzzle;
  Board? get board => _board;
  int? get packIndex => _packIndex;
  int? get gridIndex => _gridIndex;
  int? get puzzleIndex => _puzzleIndex;
  bool get loading => _loading;
  String? get error => _error;
  Map<String, bool> get settings => Map.unmodifiable(_settings);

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
      final board = saved != null
          ? boardFromProgress(
              puzzle,
              List<List<List<Map<String, dynamic>>>>.from(jsonDecode(saved)),
            )
          : boardFromPuzzle(puzzle);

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
}
