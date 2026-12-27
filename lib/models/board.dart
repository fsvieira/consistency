import 'package:consistency/models/puzzle_data.dart';

/// An item placed inside a grid cell. `v` is the item id, `x`/`y` its cell
/// coordinates and `hidden` whether it is currently visible.
class CellItem {
  final String v;
  final int x;
  final int y;
  bool hidden;

  CellItem({required this.v, required this.x, required this.y, this.hidden = false});

  factory CellItem.fromJson(Map<String, dynamic> json) => CellItem(
        v: json['v'] as String,
        x: json['x'] as int,
        y: json['y'] as int,
        hidden: json['hidden'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'v': v,
        'x': x,
        'y': y,
        'hidden': hidden,
      };

  CellItem copyWith({String? v, int? x, int? y, bool? hidden}) => CellItem(
        v: v ?? this.v,
        x: x ?? this.x,
        y: y ?? this.y,
        hidden: hidden ?? this.hidden,
      );

  @override
  String toString() => 'CellItem(v: $v, x: $x, y: $y, hidden: $hidden)';
}

/// A selected cell: coordinates plus the tapped item (null = cell background).
class CellSelection {
  final int x;
  final int y;
  final CellItem? item;

  const CellSelection({required this.x, required this.y, this.item});
}

/// The runtime game board built from a [Puzzle].
class Board {
  final int w;
  final int h;
  final List<String> solutionFlat;
  final List<List<List<CellItem>>> cells;
  final List<List<int>> cellTotals;
  final List<Clue> cluesAll;
  final List<Clue> cluesA;
  final List<Clue> cluesB;
  String clueShow; // "A", "B" or "F"

  Board({
    required this.w,
    required this.h,
    required this.solutionFlat,
    required this.cells,
    required this.cellTotals,
    required this.cluesAll,
    required this.cluesA,
    required this.cluesB,
    this.clueShow = 'A',
  });

  int get totalCells => w * h;

  int solutionIndex(int x, int y) => y * w + x;

  String solutionAt(int x, int y) => solutionFlat[solutionIndex(x, y)];

  List<CellItem> getVisible(List<CellItem> cell) =>
      cell.where((item) => !item.hidden).toList();

  int visibleCountAt(int x, int y) => cellTotals[y][x];

  int get visibleCount {
    var count = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        count += cellTotals[y][x];
      }
    }
    return count;
  }

  int progress() {
    var completed = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final visible = getVisible(cells[y][x]);
        completed += visible.isNotEmpty ? visible.length : w;
      }
    }
    final denom = h * w * h - h * w;
    if (denom == 0) return 100;
    return ((1 - (completed - w * h) / denom) * 100).floor();
  }

  bool get isSolved {
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final visible = getVisible(cells[y][x]);
        if (visible.length != 1) return false;
        if (visible.first.v != solutionAt(x, y)) return false;
      }
    }
    return true;
  }

  List<List<List<Map<String, dynamic>>>> toProgressJson() {
    return List.generate(h, (y) {
      return List.generate(w, (x) {
        return cells[y][x].map((item) => item.toJson()).toList();
      });
    });
  }
}

/// Builds a fresh board from a [Puzzle], with every item visible in every cell.
Board boardFromPuzzle(Puzzle puzzle) {
  final w = puzzle.width;
  final h = puzzle.height;
  final cells = List.generate(h, (_) {
    return List.generate(w, (_) => <CellItem>[]);
  });
  final totals = List.generate(h, (_) => List.filled(w, 0));

  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final cell = cells[y][x];
      for (var i = 0; i < w; i++) {
        cell.add(CellItem(v: 'var_${y}_$i', x: x, y: y, hidden: false));
      }
      totals[y][x] = w;
    }
  }

  final solutionFlat = puzzle.solution.expand((row) => row).toList();

  return Board(
    w: w,
    h: h,
    solutionFlat: solutionFlat,
    cells: cells,
    cellTotals: totals,
    cluesAll: puzzle.clues,
    cluesA: List<Clue>.of(puzzle.clues),
    cluesB: <Clue>[],
  );
}

/// Restores a board from a saved progress snapshot.
Board boardFromProgress(
  Puzzle puzzle,
  List<List<List<Map<String, dynamic>>>> progress,
) {
  final board = boardFromPuzzle(puzzle);
  for (var y = 0; y < board.h; y++) {
    for (var x = 0; x < board.w; x++) {
      final cell = board.cells[y][x];
      var visible = 0;
      for (var j = 0; j < cell.length; j++) {
        final item = cell[j];
        final saved = progress[y][x][j];
        item.hidden = saved['hidden'] as bool? ?? false;
        if (!item.hidden) visible++;
      }
      board.cellTotals[y][x] = visible;
    }
  }
  return board;
}
