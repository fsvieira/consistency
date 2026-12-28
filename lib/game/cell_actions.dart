import 'package:consistency/models/board.dart';

/// Finds the [CellItem] with value `v` inside the cell at `(x, y)`, or null.
CellItem? findItem(Board board, int x, int y, String v) {
  for (final item in board.cells[y][x]) {
    if (item.v == v) return item;
  }
  return null;
}

/// Whether the item `v` can be placed in the cell at `(x, y)`.
///
/// False only when the cell already has exactly `v` as its sole visible item.
bool canPlace(Board board, int x, int y, String v) {
  final visible = board.getVisible(board.cells[y][x]);
  return !(visible.length == 1 && visible.first.v == v);
}

/// Whether the item `v` can be removed (eliminated) from the cell at `(x, y)`:
/// it must be visible and the cell must keep at least one candidate.
bool canHide(Board board, int x, int y, String v) {
  final visible = board.getVisible(board.cells[y][x]);
  final itemVisible = visible.any((item) => item.v == v);
  return itemVisible && board.cellTotals[y][x] > 1;
}

/// Whether the item `v` (hidden) can be restored in the cell at `(x, y)`.
bool canRestore(Board board, int x, int y, String v) {
  final item = findItem(board, x, y, v);
  return item != null && item.hidden;
}

/// Whether placing or hiding `v` in the cell at `(x, y)` is a "bad choice".
///
/// When [placing] is true the item must match the solution; when hiding, the
/// item must NOT be the solution (eliminating the answer is a bad choice).
bool isBadChoice(Board board, int x, int y, String v, {required bool placing}) {
  final isSolution = v == board.solutionAt(x, y);
  return placing ? !isSolution : isSolution;
}

/// Makes `v` the only item visible in the cell at `(x, y)` (drops `board` to a
/// single visible candidate) and returns the item.
///
/// Mirrors the original `setItem` mutation, without UI or board cascade.
CellItem place(Board board, int x, int y, String v) {
  final item = findItem(board, x, y, v);
  if (item == null) throw StateError('Item $v not in cell ($x, $y)');
  for (final c in board.cells[y][x]) {
    c.hidden = true;
  }
  item.hidden = false;
  board.cellTotals[y][x] = 1;
  return item;
}

/// Hides `v` in the cell at `(x, y)`: it must be visible and the cell must
/// keep at least one candidate. Returns the item, or null when not applicable.
CellItem? eliminate(Board board, int x, int y, String v) {
  if (!canHide(board, x, y, v)) return null;
  final item = findItem(board, x, y, v)!;
  item.hidden = true;
  board.cellTotals[y][x] = (board.cellTotals[y][x] - 1).clamp(0, board.w);
  return item;
}

/// Makes a hidden `v` visible again in the cell at `(x, y)`. Returns the item,
/// or null when not applicable.
CellItem? restore(Board board, int x, int y, String v) {
  if (!canRestore(board, x, y, v)) return null;
  final item = findItem(board, x, y, v)!;
  item.hidden = false;
  board.cellTotals[y][x] = (board.cellTotals[y][x] + 1).clamp(1, board.w);
  return item;
}

/// Toggles a per-cell pin for item `v` at (x, y). Returns a new set where
/// each cell holds at most one pin: pinning `v` drops any other pin in the
/// same cell, and pins in other cells are kept. Passing a pin again removes it.
Set<String> togglePin(Set<String> pins, int x, int y, String v) {
  final key = '$x:$y:$v';
  final withoutCell = {
    for (final k in pins)
      if (!k.startsWith('$x:$y:')) k,
  };
  return pins.contains(key) ? withoutCell : {...withoutCell, key};
}