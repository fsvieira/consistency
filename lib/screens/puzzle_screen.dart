import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:consistency/game/cell_actions.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/providers/game_provider.dart';
import 'package:consistency/services/audio_service.dart';
import 'package:consistency/services/progress_service.dart';
import 'package:consistency/widgets/action_bar.dart';
import 'package:consistency/widgets/board_widget.dart';
import 'package:consistency/widgets/clue_bar.dart';
import 'package:consistency/widgets/confetti_overlay.dart';
import 'package:consistency/widgets/game_scaffold.dart';

/// Shared "Bad Choice" warning; reduces styling two identical dialogs.
Future<void> showBadChoiceDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Bad Choice'),
      content: const Text('This item does not belong here.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

class PuzzleScreen extends StatefulWidget {
  final int packIndex;
  final int gridIndex;
  final int puzzleIndex;
  const PuzzleScreen({
    super.key,
    required this.packIndex,
    required this.gridIndex,
    required this.puzzleIndex,
  });

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  Puzzle? _puzzle;
  Board? _board;
  bool _tryMode = false;
  Set<String> _triedKeys = {};
  CellSelection? _selected;
  Set<int> _highlightedCells = {};
  bool _loading = true;
  String? _error;
  int _progress = 0;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final game = context.read<GameProvider>();
    await game.loadPuzzle(widget.packIndex, widget.gridIndex, widget.puzzleIndex);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = game.error;
      if (game.puzzle != null && game.board != null) {
        _puzzle = game.puzzle!;
        _board = game.board!;
        _progress = _board!.progress();
      }
    });
  }

  void _play(String name) => AudioService.instance.play(name);

  Future<void> _setItem(int x, int y, CellItem item) async {
    if (_board == null) return;
    final game = context.read<GameProvider>();
    final bad = (game.settings['badchoice'] ?? true) &&
        isBadChoice(_board!, x, y, item.v, placing: true);
    if (bad) {
      _play('alert');
      await showBadChoiceDialog(context);
      return;
    }
    _play('add');
    place(_board!, x, y, item.v);
    _checkBoard();
  }

  void _removeItem(int x, int y, CellItem item) {
    if (_board == null) return;
    _play('remove');
    eliminate(_board!, x, y, item.v);
    _checkBoard();
  }

  void _restoreItem(int x, int y, CellItem item) {
    if (_board == null) return;
    _play('add');
    restore(_board!, x, y, item.v);
    _checkBoard();
  }

  void _checkBoard() {
    if (_board == null) return;
    final h = _board!.h;
    final w = _board!.w;
    for (var y = 0; y < h; y++) {
      final items = <String, List<Map<String, dynamic>>>{};
      for (var x = 0; x < w; x++) {
        final cell = _board!.cells[y][x];
        for (var c = 0; c < cell.length; c++) {
          final item = cell[c];
          if (!item.hidden) {
            items.putIfAbsent(item.v, () => [])
                .add({'cell': cell, 'item': item});
          }
        }
      }
      items.forEach((v, list) {
        // alone item in a cell that still has candidates,
        if (list.length == 1) {
          final entry = list.first;
          final item = entry['item'] as CellItem;
          if (_board!.cellTotals[item.y][item.x] > 1) {
            _setItem(item.x, item.y, item);
            return;
          }
        }
        // value present in multiple cells: clear it from already-set cells,
        if (list.length > 1) {
          var removed = false;
          for (var i = list.length - 1; i >= 0; i--) {
            final entry = list[i];
            final cell = entry['cell'] as List<CellItem>;
            int cx = 0, cy = 0;
            for (var yy = 0; yy < h; yy++) {
              for (var xx = 0; xx < w; xx++) {
                if (_board!.cells[yy][xx] == cell) {
                  cx = xx;
                  cy = yy;
                }
              }
            }
            if (_board!.cellTotals[cy][cx] == 1) {
              list.removeAt(i);
              removed = true;
            }
          }
          if (removed && list.isNotEmpty) {
            final item = list.first['item'] as CellItem;
            _removeItem(item.x, item.y, item);
            return;
          }
        }
      });
    }
    _checkSolution();
  }

  Future<void> _checkSolution() async {
    if (_board == null) return;
    var completed = 0;
    var result = true;
    for (var y = 0; y < _board!.h; y++) {
      for (var x = 0; x < _board!.w; x++) {
        final visible = _board!.getVisible(_board!.cells[y][x]);
        completed += visible.isNotEmpty ? visible.length : _board!.w;
        if (visible.length != 1) {
          result = false;
        } else if (visible.first.v != _board!.solutionAt(x, y)) {
          completed += _board!.w - 1;
          result = false;
        }
      }
    }
    final denom = _board!.h * _board!.w * _board!.h - _board!.h * _board!.w;
    _progress = denom == 0 ? 100 : ((1 - (completed - _board!.w * _board!.h) / denom) * 100).floor();

    if (_progress != 100) {
      _saveProgress();
    }

    if (result && mounted) {
      _play('win');
      ProgressService.instance.setProgress(
        widget.packIndex, widget.gridIndex, widget.puzzleIndex, 100,
      );
      ProgressService.instance.saveBoard(
        widget.packIndex, widget.gridIndex, widget.puzzleIndex,
        List.generate(_board!.h, (_) => List.generate(_board!.w, (_) => <Map<String, dynamic>>[])),
      );
      setState(() {});
      await _showVictory();
      if (mounted) context.pop();
    }
    setState(() {});
  }

  Future<void> _showVictory() {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) => ConfettiOverlay(
        title: 'Parabéns!',
        message: 'Puzzle resolvido!',
        onDone: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _saveProgress() async {
    if (_board == null) return;
    final progress = _board!.toProgressJson();
    await ProgressService.instance.saveBoard(
      widget.packIndex, widget.gridIndex, widget.puzzleIndex, progress,
    );
    await ProgressService.instance.setProgress(
      widget.packIndex, widget.gridIndex, widget.puzzleIndex, _progress,
    );
  }

  void _restart() {
    if (_puzzle == null) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Restart'),
        content: const Text('Restart the puzzle?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _board = boardFromPuzzle(_puzzle!);
                _selected = null;
                _highlightedCells = {};
                _triedKeys = {};
                _progress = _board!.progress();
                _saveProgress();
              });
            },
            child: const Text('Restart'),
          ),
        ],
      ),
    );
  }

  void _toggleTryMode() {
    setState(() {
      _tryMode = !_tryMode;
      _triedKeys = {};
    });
  }

  List<Clue> get _activeClues {
    if (_board == null) return [];
    switch (_board!.clueShow) {
      case 'B': return _board!.cluesB;
      case 'F':
        final sel = _selected?.item;
        if (sel == null) return [];
        return _board!.cluesAll.where((c) {
          return c.type != 'item' &&
              (c.a.v == sel.v || (c.b != null && c.b!.v == sel.v));
        }).toList();
      default:
        return _board!.cluesA;
    }
  }

  /// Cells to highlight based on the selected item and its clue relationships.
  Set<int> _computeHighlightedCells() {
    final sel = _selected?.item;
    if (_board == null || sel == null) return {};
    final keys = <int>{};
    for (final c in _board!.cluesAll) {
      String? other;
      if (c.a.v == sel.v) {
        other = c.b?.v;
      } else if (c.b != null && c.b!.v == sel.v) {
        other = c.a.v;
      }
      if (other == null) continue;
      // Find the solution position of the other item,
      for (var y = 0; y < _board!.h; y++) {
        for (var x = 0; x < _board!.w; x++) {
          if (_board!.solutionAt(x, y) == other) {
            keys.add(y * _board!.w + x);
          }
        }
      }
    }
    return keys;
  }

  void _select(CellSelection selection) {
    setState(() {
      _selected = selection;
      _highlightedCells =
          selection.item == null ? {} : _computeHighlightedCells();
    });
  }

  void _clearSelection() {
    setState(() {
      _selected = null;
      _highlightedCells = {};
    });
  }

  void _toggleTriedKey(int x, int y, String v) {
    final key = '$x:$y:$v';
    setState(() {
      final kept = <String>{
        for (final k in _triedKeys)
          if (!k.startsWith('$x:$y:')) k,
      };
      if (!kept.contains(key)) kept.add(key);
      _triedKeys = kept;
    });
  }

  void _onCellTap(int x, int y, String? v) {
    if (_board == null) return;
    if (v == null) {
      // Cell background: select the cell without an item.
      final current = _selected;
      if (current != null && current.x == x && current.y == y) {
        _clearSelection();
      } else {
        _select(CellSelection(x: x, y: y));
      }
      return;
    }
    final cell = _board!.cells[y][x];
    final item = cell.firstWhere((it) => it.v == v);
    if (_tryMode) {
      _toggleTriedKey(x, y, v);
    }
    final current = _selected;
    if (current != null && current.x == x && current.y == y &&
        current.item?.v == v) {
      _clearSelection();
      return;
    }
    _select(CellSelection(x: x, y: y, item: item));
  }

  void _moveClue(Clue clue) {
    if (_board == null) return;
    _play('click');
    setState(() {
      if (_board!.clueShow == 'A') {
        _board!.cluesA.remove(clue);
        _board!.cluesB.add(clue);
        if (_board!.cluesA.isEmpty) _board!.clueShow = 'B';
      } else if (_board!.clueShow == 'B') {
        _board!.cluesB.remove(clue);
        _board!.cluesA.add(clue);
        if (_board!.cluesB.isEmpty) _board!.clueShow = 'A';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const GameScaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return GameScaffold(
        appBar: AppBar(title: const Text('Puzzle')),
        body: Center(child: Text('Error: $_error')),
      );
    }
    if (_board == null || _puzzle == null) {
      return GameScaffold(
        appBar: AppBar(title: const Text('Puzzle')),
        body: const Center(child: Text('Erro ao carregar o puzzle')),
      );
    }

    final sel = _selected;
    final selectedItem = sel?.item;

    return GameScaffold(
      appBar: AppBar(
        title: Text('Puzzle ${widget.puzzleIndex + 1}'),
        actions: [
          IconButton(
            icon: Icon(_tryMode ? Icons.lightbulb : Icons.lightbulb_outline),
            onPressed: _toggleTryMode,
            tooltip: 'Try mode',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _restart,
            tooltip: 'Restart',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: BoardWidget(
                  board: _board!,
                  selectedX: sel?.x,
                  selectedY: sel?.y,
                  selectedV: selectedItem?.v,
                  highlightedCellKeys: _highlightedCells,
                  onCellTap: _onCellTap,
                  tryMode: _tryMode,
                  triedKeys: _triedKeys,
                ),
              ),
            ),
          ),
          if (sel != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) =>
                    FadeTransition(opacity: anim, child: child),
                child: ActionBar(
                  key: ValueKey('${sel.x}:${sel.y}:${selectedItem?.v}'),
                  selection: sel,
                  candidates: _board!.cells[sel.y][sel.x],
                  canPlace: selectedItem != null &&
                      canPlace(_board!, sel.x, sel.y, selectedItem.v),
                  canHide: selectedItem != null &&
                      canHide(_board!, sel.x, sel.y, selectedItem.v),
                  canRestore: selectedItem != null &&
                      canRestore(_board!, sel.x, sel.y, selectedItem.v),
                  onPlace: () async {
                    if (selectedItem == null) return;
                    await _setItem(sel.x, sel.y, selectedItem);
                    if (mounted) setState(() {});
                  },
                  onEliminate: () {
                    if (selectedItem == null) return;
                    final bad = (_board != null) &&
                        isBadChoice(_board!, sel.x, sel.y, selectedItem.v,
                            placing: false);
                    if (bad &&
                        (context.read<GameProvider>().settings['badchoice'] ??
                            true)) {
                      _play('alert');
                      showBadChoiceDialog(context);
                      return;
                    }
                    _removeItem(sel.x, sel.y, selectedItem);
                    setState(() {});
                  },
                  onRestore: () {
                    if (selectedItem == null) return;
                    _restoreItem(sel.x, sel.y, selectedItem);
                    setState(() {});
                  },
                  onSelect: (item) =>
                      _select(CellSelection(x: sel.x, y: sel.y, item: item)),
                  onClear: _clearSelection,
                ),
              ),
            ),
            const SizedBox(height: 4),
          ] else
            const SizedBox(height: 8),
          const Divider(),
          Expanded(
            flex: 2,
            child: ClueBar(
              show: _board!.clueShow,
              onShowChanged: (value) => setState(() => _board!.clueShow = value),
              clues: _activeClues,
              selectedV: selectedItem?.v,
              progress: _progress,
              onClueTap: _moveClue,
            ),
          ),
        ],
      ),
    );
  }
}