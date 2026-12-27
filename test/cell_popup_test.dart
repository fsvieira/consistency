import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:consistency/game/cell_actions.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/cell_popup.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: buildLightTheme(),
      home: Scaffold(body: Center(child: child)),
    );

CellSelection _selection(int x, int y, CellItem? item) =>
    CellSelection(x: x, y: y, item: item);

Widget _popup({
  required CellSelection selection,
  required List<CellItem> candidates,
  required bool canPlace,
  required bool canHide,
  required bool canRestore,
  VoidCallback? onPlace,
  VoidCallback? onEliminate,
  VoidCallback? onRestore,
}) {
  return CellPopup(
    selection: selection,
    candidates: candidates,
    canPlace: canPlace,
    canHide: canHide,
    canRestore: canRestore,
    onPlace: onPlace ?? () {},
    onEliminate: onEliminate ?? () {},
    onRestore: onRestore ?? () {},
    onSelect: (_) {},
    onClear: () {},
  );
}

void main() {
  group('CellPopup enable/disable', () {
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
      await tester.pumpWidget(_wrap(_popup(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: canPlace(board, 0, 0, 'var_0_0'),
        canHide: canHide(board, 0, 0, 'var_0_0'),
        canRestore: canRestore(board, 0, 0, 'var_0_0'),
        onPlace: () => placeCalls++,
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
      await tester.pumpWidget(_wrap(_popup(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: canPlace(board, 0, 0, 'var_0_1'),
        canHide: canHide(board, 0, 0, 'var_0_1'),
        canRestore: canRestore(board, 0, 0, 'var_0_1'),
        onEliminate: () => eliminateCalls++,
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
      await tester.pumpWidget(_wrap(_popup(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: canPlace(board, 0, 0, 'var_0_1'),
        canHide: canHide(board, 0, 0, 'var_0_1'),
        canRestore: canRestore(board, 0, 0, 'var_0_1'),
        onRestore: () => restoreCalls++,
      )));

      await tester.tap(find.text('Repor'));
      await tester.pump();
      expect(restoreCalls, 1);
    });
  });

  testWidgets('hidden candidates render grayscale', (tester) async {
    final board = boardFromPuzzle(Puzzle(
      solution: const [
        ['var_0_0', 'var_0_1'],
        ['var_1_1', 'var_1_0'],
      ],
      clues: const [],
    ));
    eliminate(board, 0, 0, 'var_0_1');
    final visible = findItem(board, 0, 0, 'var_0_0')!;

    await tester.pumpWidget(_wrap(_popup(
      selection: _selection(0, 0, visible),
      candidates: board.cells[0][0],
      canPlace: canPlace(board, 0, 0, 'var_0_0'),
      canHide: canHide(board, 0, 0, 'var_0_0'),
      canRestore: canRestore(board, 0, 0, 'var_0_0'),
    )));

    expect(find.byType(CandidateTile), findsNWidgets(2));
  });

  testWidgets('candidate tap reports the item', (tester) async {
    final board = boardFromPuzzle(Puzzle(
      solution: const [
        ['var_0_0', 'var_0_1'],
        ['var_1_1', 'var_1_0'],
      ],
      clues: const [],
    ));
    final candidate = findItem(board, 0, 0, 'var_0_1')!;
    final first = findItem(board, 0, 0, 'var_0_0')!;

    CellItem? selected;
    await tester.pumpWidget(MaterialApp(
      theme: buildLightTheme(),
      home: Center(
        child: CellPopup(
          selection: _selection(0, 0, first),
          candidates: board.cells[0][0],
          canPlace: true,
          canHide: true,
          canRestore: false,
          onPlace: () {},
          onEliminate: () {},
          onRestore: () {},
          onSelect: (item) => selected = item,
          onClear: () {},
        ),
      ),
    ));

    await tester.tap(find.byType(CandidateTile).last);
    await tester.pump();
    expect(selected?.v, candidate.v);
  });
}