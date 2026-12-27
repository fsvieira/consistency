import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:consistency/game/cell_actions.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/action_bar.dart';
import 'package:consistency/widgets/clue_bar.dart';
import 'package:consistency/widgets/clue_chip.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: buildLightTheme(),
      home: Scaffold(body: SizedBox(height: 300, child: child)),
    );

CellSelection _selection(int x, int y, CellItem? item) =>
    CellSelection(x: x, y: y, item: item);

void main() {
  group('ActionBar enable/disable', () {
    testWidgets('place disabled when item already alone in the cell',
        (tester) async {
      final board = boardFromPuzzle(Puzzle(
        solution: const [
          ['var_0_0', 'var_0_1'],
          ['var_1_1', 'var_1_0'],
        ],
        clues: const [],
      ));
      place(board, 0, 0, 'var_0_0');
      final item = findItem(board, 0, 0, 'var_0_0')!;

      var placeCalls = 0;
      await tester.pumpWidget(_wrap(ActionBar(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: canPlace(board, 0, 0, 'var_0_0'),
        canHide: canHide(board, 0, 0, 'var_0_0'),
        canRestore: canRestore(board, 0, 0, 'var_0_0'),
        onPlace: () => placeCalls++,
        onEliminate: () {},
        onRestore: () {},
        onSelect: (_) {},
        onClear: () {},
      )));

      await tester.tap(find.text('Colocar'));
      await tester.pump();
      expect(placeCalls, 0);
    });

    testWidgets('eliminate enabled when item is a removable candidate',
        (tester) async {
      final board = boardFromPuzzle(Puzzle(
        solution: const [
          ['var_0_0', 'var_0_1'],
          ['var_1_1', 'var_1_0'],
        ],
        clues: const [],
      ));
      final item = findItem(board, 0, 0, 'var_0_1')!;

      var eliminateCalls = 0;
      await tester.pumpWidget(_wrap(ActionBar(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: canPlace(board, 0, 0, 'var_0_1'),
        canHide: canHide(board, 0, 0, 'var_0_1'),
        canRestore: canRestore(board, 0, 0, 'var_0_1'),
        onPlace: () {},
        onEliminate: () => eliminateCalls++,
        onRestore: () {},
        onSelect: (_) {},
        onClear: () {},
      )));

      await tester.tap(find.text('Eliminar'));
      await tester.pump();
      expect(eliminateCalls, 1);
    });

    testWidgets('restore only enabled for a hidden item', (tester) async {
      final board = boardFromPuzzle(Puzzle(
        solution: const [
          ['var_0_0', 'var_0_1'],
          ['var_1_1', 'var_1_0'],
        ],
        clues: const [],
      ));
      eliminate(board, 0, 0, 'var_0_1');
      final item = findItem(board, 0, 0, 'var_0_1')!;

      var restoreCalls = 0;
      await tester.pumpWidget(_wrap(ActionBar(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: canPlace(board, 0, 0, 'var_0_1'),
        canHide: canHide(board, 0, 0, 'var_0_1'),
        canRestore: canRestore(board, 0, 0, 'var_0_1'),
        onPlace: () {},
        onEliminate: () {},
        onRestore: () => restoreCalls++,
        onSelect: (_) {},
        onClear: () {},
      )));

      await tester.tap(find.text('Repor'));
      await tester.pump();
      expect(restoreCalls, 1);
    });
  });

  group('ClueBar onClueTap', () {
    final clue = Clue(
      type: 'immediately to the left of',
      a: ClueRef(v: 'var_0_1', y: 0),
      b: ClueRef(v: 'var_0_2', y: 0),
    );

    testWidgets('chip tap reports the clue in A mode', (tester) async {
      Clue? tapped;
      await tester.pumpWidget(_wrap(ClueBar(
        show: 'A',
        onShowChanged: (_) {},
        clues: [clue],
        progress: 10,
        onClueTap: (c) => tapped = c,
      )));

      await tester.tap(find.byType(ClueChip));
      await tester.pump();
      expect(tapped, same(clue));
    });

    testWidgets('empty hint keeps showing with onClueTap set', (tester) async {
      await tester.pumpWidget(_wrap(ClueBar(
        show: 'F',
        onShowChanged: (_) {},
        clues: const [],
        selectedV: null,
        progress: 42,
        onClueTap: (_) {},
      )));
      expect(
        find.text('Selecciona um item do tabuleiro'),
        findsOneWidget,
      );
    });
  });
}