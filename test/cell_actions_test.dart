import 'package:flutter_test/flutter_test.dart';
import 'package:consistency/game/cell_actions.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/models/puzzle_data.dart';

Puzzle _puzzle() => Puzzle(
      solution: const [
        ['var_0_0', 'var_0_1'],
        ['var_1_1', 'var_1_0'],
      ],
      clues: const [],
    );

void main() {
  group('canPlace', () {
    test('false when the item is already the sole visible one', () {
      final board = boardFromPuzzle(_puzzle());
      place(board, 0, 0, 'var_0_0');
      expect(canPlace(board, 0, 0, 'var_0_0'), isFalse);
      expect(canPlace(board, 0, 0, 'var_0_1'), isTrue);
    });

    test('true on a fresh multi-candidate cell', () {
      final board = boardFromPuzzle(_puzzle());
      expect(canPlace(board, 1, 1, 'var_1_0'), isTrue);
      expect(canPlace(board, 1, 1, 'var_1_1'), isTrue);
    });
  });

  group('canHide', () {
    test('true while the cell has more than one candidate', () {
      final board = boardFromPuzzle(_puzzle());
      expect(canHide(board, 0, 0, 'var_0_0'), isTrue);
    });

    test('false for a hidden item', () {
      final board = boardFromPuzzle(_puzzle());
      eliminate(board, 0, 0, 'var_0_1');
      expect(canHide(board, 0, 0, 'var_0_1'), isFalse);
    });

    test('false on the last visible candidate', () {
      final board = boardFromPuzzle(_puzzle());
      eliminate(board, 0, 0, 'var_0_1');
      expect(canHide(board, 0, 0, 'var_0_0'), isFalse);
    });
  });

  group('canRestore', () {
    test('true only for a hidden item', () {
      final board = boardFromPuzzle(_puzzle());
      eliminate(board, 0, 0, 'var_0_1');
      expect(canRestore(board, 0, 0, 'var_0_1'), isTrue);
      expect(canRestore(board, 0, 0, 'var_0_0'), isFalse);
    });

    test('false in a fresh board', () {
      final board = boardFromPuzzle(_puzzle());
      expect(canRestore(board, 0, 0, 'var_0_0'), isFalse);
    });
  });

  group('isBadChoice', () {
    test('placing a wrong item is bad', () {
      final board = boardFromPuzzle(_puzzle());
      expect(isBadChoice(board, 0, 0, 'var_0_1', placing: true), isTrue);
    });

    test('placing the solution is not bad', () {
      final board = boardFromPuzzle(_puzzle());
      expect(isBadChoice(board, 0, 0, 'var_0_0', placing: true), isFalse);
    });

    test('hiding the solution is bad', () {
      final board = boardFromPuzzle(_puzzle());
      expect(isBadChoice(board, 0, 0, 'var_0_0', placing: false), isTrue);
    });

    test('hiding a non-solution is not bad', () {
      final board = boardFromPuzzle(_puzzle());
      expect(isBadChoice(board, 0, 0, 'var_0_1', placing: false), isFalse);
    });
  });

  group('mutations', () {
    test('place makes the item the only visible one', () {
      final board = boardFromPuzzle(_puzzle());
      place(board, 1, 1, 'var_1_0');
      expect(board.getVisible(board.cells[1][1]).length, 1);
      expect(board.getVisible(board.cells[1][1]).first.v, 'var_1_0');
      expect(board.cellTotals[1][1], 1);
    });

    test('eliminate hides only the given item', () {
      final board = boardFromPuzzle(_puzzle());
      eliminate(board, 0, 0, 'var_0_1');
      expect(board.getVisible(board.cells[0][0]).map((i) => i.v), ['var_0_0']);
      expect(board.cellTotals[0][0], 1);
    });

    test('restore brings a hidden item back', () {
      final board = boardFromPuzzle(_puzzle());
      eliminate(board, 0, 1, 'var_1_0');
      expect(board.cellTotals[1][0], 1);
      restore(board, 0, 1, 'var_1_0');
      expect(board.cellTotals[1][0], 2);
      final item = findItem(board, 0, 1, 'var_1_0');
      expect(item?.hidden, isFalse);
    });

    test('eliminate never drops below one visible candidate', () {
      final board = boardFromPuzzle(_puzzle());
      eliminate(board, 0, 0, 'var_0_1');
      expect(eliminate(board, 0, 0, 'var_0_0'), isNull);
      expect(board.cellTotals[0][0], 1);
    });
  });

  group('togglePin', () {
    test('pins in different cells coexist', () {
      final pins = togglePin(togglePin({}, 0, 0, 'var_0_0'), 1, 1, 'var_1_0');
      expect(pins, {'0:0:var_0_0', '1:1:var_1_0'});
    });

    test('pinning B in the same cell replaces A', () {
      var pins = togglePin({}, 0, 0, 'var_0_0');
      pins = togglePin(pins, 1, 1, 'var_1_0');
      pins = togglePin(pins, 0, 0, 'var_0_1');
      expect(pins, {'0:0:var_0_1', '1:1:var_1_0'});
      expect(pins, isNot(contains('0:0:var_0_0')));
    });

    test('pinning again removes it', () {
      var pins = togglePin({}, 0, 0, 'var_0_1');
      pins = togglePin(pins, 1, 1, 'var_1_0');
      pins = togglePin(pins, 0, 0, 'var_0_1');
      expect(pins, isNot(contains('0:0:var_0_1')));
      expect(pins, contains('1:1:var_1_0'));
    });

    test('toggle removes only the pin of that cell', () {
      var pins = togglePin(togglePin({}, 0, 0, 'var_0_0'), 1, 1, 'var_1_0');
      pins = togglePin(pins, 1, 1, 'var_1_0');
      expect(pins, {'0:0:var_0_0'});
    });
  });
}