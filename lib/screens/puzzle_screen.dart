import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:consistency/game/cell_actions.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/providers/game_provider.dart';
import 'package:consistency/services/ads_service.dart';
import 'package:consistency/services/audio_service.dart';
import 'package:consistency/services/progress_service.dart';
import 'package:consistency/services/review_service.dart';
import 'package:consistency/widgets/board_widget.dart';
import 'package:consistency/widgets/cell_popup.dart';
import 'package:consistency/widgets/clue_bar.dart';
import 'package:consistency/widgets/clue_legend.dart';
import 'package:consistency/widgets/clue_meaning_card.dart';
import 'package:consistency/widgets/confetti_overlay.dart';
import 'package:consistency/widgets/game_scaffold.dart';
import 'package:consistency/widgets/intro_coachmarks.dart';

/// Shared "Bad Choice" warning; the message depends on the action context:
/// placing a wrong item vs eliminating the correct one.
Future<void> showBadChoiceDialog(BuildContext context, {required bool placing}) {
  final l10n = AppLocalizations.of(context);
  var disable = false;
  return showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(placing
            ? l10n.badChoicePlaceTitle
            : l10n.badChoiceEliminateTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(placing
                ? l10n.badChoicePlaceMessage
                : l10n.badChoiceEliminateMessage),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: disable,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.badChoiceDisableAlert),
              subtitle: Text(l10n.badChoiceReenableInSettings),
              onChanged: (v) => setState(() => disable = v ?? false),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (disable) {
                context.read<GameProvider>().setSetting('badchoice', false);
              }
              Navigator.pop(context);
            },
            child: Text(l10n.ok),
          ),
        ],
      ),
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
  Set<String> _highlightKeys = {};
  CellSelection? _selected;
  Set<int> _highlightedCells = {};
  OverlayEntry? _popupEntry;
  bool _loading = true;
  String? _error;
  int _progress = 0;
  bool _showIntro = false;
  bool _helpMode = false;
  final GlobalKey<State<StatefulWidget>> _boardKey = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _clueBarKey = GlobalKey();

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
        _showIntro = !(game.settings['intro'] ?? false);
      }
    });
  }

  void _finishIntro() {
    context.read<GameProvider>().setSetting('intro', true);
    setState(() => _showIntro = false);
  }

  void _showClueMeaning(Clue clue) {
    final l10n = AppLocalizations.of(context);
    final index = _board!.cluesA.contains(clue)
        ? _board!.cluesA.indexOf(clue)
        : _board!.cluesB.indexOf(clue);
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClueMeaningCard(
                  clue: clue,
                  colorIndex: index < 0 ? 0 : index,
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.ok),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _toggleHelpMode() {
    _play('click');
    setState(() => _helpMode = !_helpMode);
  }

  void _showClueLegend() {
    final l10n = AppLocalizations.of(context);
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ClueLegend(),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.ok),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _play(String name) => AudioService.instance.play(name);

  @override
  void dispose() {
    _closePopup();
    super.dispose();
  }

  Future<bool> _setItem(int x, int y, CellItem item) async {
    if (_board == null) return false;
    final game = context.read<GameProvider>();
    final bad = (game.settings['badchoice'] ?? true) &&
        isBadChoice(_board!, x, y, item.v, placing: true);
    if (bad) {
      _play('alert');
      _clearSelection();
      _closePopup();
      await showBadChoiceDialog(context, placing: true);
      return false;
    }
    _play('add');
    place(_board!, x, y, item.v);
    _checkBoard();
    _pruneHighlightForCell(x, y);
    return true;
  }

  void _removeItem(int x, int y, CellItem item) {
    if (_board == null) return;
    _play('remove');
    eliminate(_board!, x, y, item.v);
    _checkBoard();
    _pruneHighlightForCell(x, y);
  }

  void _restoreItem(int x, int y, CellItem item) {
    if (_board == null) return;
    _play('add');
    restore(_board!, x, y, item.v);
    _checkBoard();
    _pruneHighlightForCell(x, y);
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
      await ProgressService.instance.setProgress(
        widget.packIndex, widget.gridIndex, widget.puzzleIndex, 100,
      );
      await ProgressService.instance.saveBoard(
        widget.packIndex, widget.gridIndex, widget.puzzleIndex,
        List.generate(_board!.h, (_) => List.generate(_board!.w, (_) => <Map<String, dynamic>>[])),
      );
      setState(() {});
      await _showVictory();
      if (!mounted) return;
      final wins = await ProgressService.instance.incrementTotalWins();
      final alreadyAsked = await ProgressService.instance.getReviewAsked();
      if (ReviewService.shouldRequestReview(wins, alreadyAsked)) {
        await ReviewService.instance.maybeRequestReview();
      }
      if (AdsService.shouldShowAdOnWin(wins)) {
        await AdsService.instance.showIfReady();
      }
      if (mounted) context.pop();
    }
    setState(() {});
  }

  Future<void> _showVictory() {
    final l10n = AppLocalizations.of(context);
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) => ConfettiOverlay(
        title: l10n.victoryTitle,
        message: l10n.victoryMessage,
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
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.restart),
        content: Text(l10n.restartPuzzle),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() {
                _board = boardFromPuzzle(_puzzle!);
                _selected = null;
                _highlightedCells = {};
                _highlightKeys = {};
                _progress = _board!.progress();
                _saveProgress();
              });
              final totalWins = await ProgressService.instance.getTotalWins();
              if (AdsService.shouldShowAdOnRestart(totalWins)) {
                await AdsService.instance.showIfReady();
              }
            },
            child: Text(l10n.restart),
          ),
        ],
      ),
    );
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
    _refreshPopup();
  }

  void _clearSelection() {
    setState(() {
      _selected = null;
      _highlightedCells = {};
    });
    _refreshPopup();
  }

  void _toggleHighlightKey(int x, int y, String v) {
    setState(() {
      _highlightKeys = togglePin(_highlightKeys, x, y, v);
    });
  }

  void _clearAllHighlights() {
    if (_highlightKeys.isEmpty) return;
    _play('click');
    setState(() => _highlightKeys = {});
    _refreshPopup();
  }

  /// Removes any highlight in cell (x, y) whose item is no longer visible.
  void _pruneHighlightForCell(int x, int y) {
    if (_board == null || _highlightKeys.isEmpty) return;
    final toRemove = <String>{
      for (final k in _highlightKeys)
        if (k.startsWith('$x:$y:')) k,
    };
    if (toRemove.isEmpty) return;
    for (final k in toRemove) {
      final visible = _board!.getVisible(_board!.cells[y][x]);
      if (!visible.any((item) => k == '$x:$y:${item.v}')) {
        setState(() {
          _highlightKeys = {
            for (final kept in _highlightKeys)
              if (kept != k) kept,
          };
        });
      }
    }
  }

  void _onCellTap(int x, int y, String? v, Offset globalCenter) {
    if (_board == null) return;
    if (v == null) {
      // Cell with no visible item: select the cell and open the popup so the
      // hidden candidates can be restored.
      final current = _selected;
      if (current != null && current.x == x && current.y == y) {
        _clearSelection();
        _closePopup();
      } else {
        _select(CellSelection(x: x, y: y));
        _openPopup(x, y, globalCenter);
      }
      return;
    }
    final cell = _board!.cells[y][x];
    final item = cell.firstWhere((it) => it.v == v);
    final current = _selected;
    if (current != null && current.x == x && current.y == y &&
        current.item?.v == v) {
      _clearSelection();
      _closePopup();
      return;
    }
    _select(CellSelection(x: x, y: y, item: item));
    _openPopup(x, y, globalCenter);
  }

  void _openPopup(int x, int y, Offset globalCenter) {
    _closePopup();
    if (_board == null) return;
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (popupContext) =>
          _buildPopupOverlay(popupContext, globalCenter, x, y),
    );
    _popupEntry = entry;
    overlay.insert(entry);
  }

  void _closePopup() {
    _popupEntry?.remove();
    _popupEntry = null;
  }

  void _refreshPopup() => _popupEntry?.markNeedsBuild();

  Widget _buildPopupOverlay(BuildContext context, Offset anchor, int x, int y) {
    final screenW = MediaQuery.sizeOf(context).width;
    final screenH = MediaQuery.sizeOf(context).height;
    const margin = 12.0;
    const popupHeight = 240.0;
    final width = math.min(340.0, screenW - margin * 2);
    var left = anchor.dx;
    var top = anchor.dy;
    if (left + width > screenW - margin) left = screenW - width - margin;
    if (left < margin) left = margin;
    if (top + popupHeight > screenH - margin) {
      top = screenH - popupHeight - margin;
    }
    if (top < margin) top = margin;
    return Stack(
      children: [
        // Transparent barrier: any tap outside the card closes the popup.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _closePopup,
            child: const SizedBox.expand(),
          ),
        ),
        Positioned(
          left: left,
          top: top,
          width: width,
          child: _buildPopupCard(x, y),
        ),
      ],
    );
  }

  Widget _buildPopupCard(int x, int y) {
    final board = _board;
    final selected = _selected;
    if (board == null || selected == null ||
        selected.x != x || selected.y != y) {
      return const SizedBox.shrink();
    }
    final item = selected.item;
    return CellPopup(
      selection: selected,
      candidates: board.cells[y][x],
      clues: item == null
          ? const []
          : [
              for (final c in board.cluesAll)
                if (c.a.v == item.v || (c.b != null && c.b!.v == item.v)) c,
            ],
      canPlace: item != null && canPlace(board, x, y, item.v),
      canHide: item != null && canHide(board, x, y, item.v),
      canRestore: item != null && canRestore(board, x, y, item.v),
      canHighlight: item != null && !item.hidden,
      highlighted:
          item != null && _highlightKeys.contains('$x:$y:${item.v}'),
      onPlace: () {
        final it = _selected?.item;
        if (it == null) return;
        _setItem(x, y, it).then((placed) {
          if (!mounted) return;
          if (placed) {
            _clearSelection();
            _closePopup();
          }
        });
      },
      onEliminate: () {
        final it = _selected?.item;
        if (it == null) return;
        final bad = _board != null &&
            isBadChoice(_board!, x, y, it.v, placing: false);
        if (bad &&
            (context.read<GameProvider>().settings['badchoice'] ?? true)) {
          _play('alert');
          _clearSelection();
          _closePopup();
          showBadChoiceDialog(context, placing: false);
          return;
        }
        _removeItem(x, y, it);
        _clearSelection();
        _closePopup();
      },
      onRestore: () {
        final it = _selected?.item;
        if (it == null) return;
        _restoreItem(x, y, it);
        setState(() {});
        _refreshPopup();
      },
      onHighlight: () {
        final it = _selected?.item;
        if (it == null || it.hidden) return;
        _toggleHighlightKey(x, y, it.v);
        _refreshPopup();
      },
      onSelect: (item) => _select(CellSelection(x: x, y: y, item: item)),
    );
  }

  void _moveClue(Clue clue) {
    if (_board == null) return;
    _play('click');
    setState(() {
      if (_board!.cluesA.remove(clue)) {
        _board!.cluesB.add(clue);
      } else if (_board!.cluesB.remove(clue)) {
        _board!.cluesA.add(clue);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return const GameScaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return GameScaffold(
        appBar: AppBar(title: Text(l10n.puzzleTitle(widget.puzzleIndex + 1))),
        body: Center(child: Text('${l10n.errorPrefix}$_error')),
      );
    }
    if (_board == null || _puzzle == null) {
      return GameScaffold(
        appBar: AppBar(title: Text(l10n.puzzleTitle(widget.puzzleIndex + 1))),
        body: Center(child: Text(l10n.errorLoadingPuzzle)),
      );
    }

    final sel = _selected;
    final selectedItem = sel?.item;

    final content = Column(
      children: [
        Expanded(
          flex: 4,
          child: Center(
            child: Padding(
              key: _boardKey,
              padding: const EdgeInsets.all(12),
              child: BoardWidget(
                board: _board!,
                selectedX: sel?.x,
                selectedY: sel?.y,
                selectedV: selectedItem?.v,
                highlightedCellKeys: _highlightedCells,
                onCellTap: _onCellTap,
                highlightKeys: _highlightKeys,
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Divider(),
        ),
        Expanded(
          key: _clueBarKey,
          flex: 2,
          child: ClueBar(
            cluesA: _board!.cluesA,
            cluesB: _board!.cluesB,
            progress: _progress,
            onClueTap: _moveClue,
            onClueExplain: _showClueMeaning,
            helpMode: _helpMode,
            onHelpToggle: _toggleHelpMode,
            onLegendTap: _showClueLegend,
          ),
        ),
      ],
    );

    final scaffold = GameScaffold(
      appBar: AppBar(
        title: Text(l10n.puzzleTitle(widget.puzzleIndex + 1)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _restart,
            tooltip: l10n.restart,
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: _highlightKeys.isNotEmpty,
              label: Text('${_highlightKeys.length}'),
              child: Icon(
                _highlightKeys.isEmpty
                    ? Icons.push_pin_outlined
                    : Icons.push_pin,
              ),
            ),
            tooltip: l10n.clearHighlights,
            onPressed: _highlightKeys.isEmpty ? null : _clearAllHighlights,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l10n.settings,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: content,
    );

    if (_showIntro) {
      return Stack(
        children: [
          scaffold,
          Positioned.fill(
            child: IntroCoachMarks(
              boardKey: _boardKey,
              clueBarKey: _clueBarKey,
              onDone: _finishIntro,
            ),
          ),
        ],
      );
    }
    return scaffold;
  }
}