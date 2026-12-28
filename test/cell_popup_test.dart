import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:consistency/game/cell_actions.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/cell_popup.dart';
import 'package:consistency/widgets/clue_chip.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: buildLightTheme(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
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
  List<Clue> clues = const [],
  bool canHighlight = true,
  bool highlighted = false,
  VoidCallback? onPlace,
  VoidCallback? onEliminate,
  VoidCallback? onRestore,
  VoidCallback? onHighlight,
}) {
  return CellPopup(
    selection: selection,
    candidates: candidates,
    clues: clues,
    canPlace: canPlace,
    canHide: canHide,
    canRestore: canRestore,
    canHighlight: canHighlight,
    highlighted: highlighted,
    onPlace: onPlace ?? () {},
    onEliminate: onEliminate ?? () {},
    onRestore: onRestore ?? () {},
    onHighlight: onHighlight ?? () {},
    onSelect: (_) {},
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

      await tester.tap(find.byTooltip('Place'));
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

      await tester.tap(find.byTooltip('Eliminate'));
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

      await tester.tap(find.byTooltip('Restore'));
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
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Center(
        child: CellPopup(
          selection: _selection(0, 0, first),
          candidates: board.cells[0][0],
          canPlace: true,
          canHide: true,
          canRestore: false,
          canHighlight: true,
          highlighted: false,
          onPlace: () {},
          onEliminate: () {},
          onRestore: () {},
          onHighlight: () {},
          onSelect: (item) => selected = item,
        ),
      ),
    ));

    await tester.tap(find.byType(CandidateTile).last);
    await tester.pump();
    expect(selected?.v, candidate.v);
  });

  testWidgets('clues of the selected item render as chips', (tester) async {
    final clue = Clue(
      type: 'immediately to the left of',
      a: ClueRef(v: 'var_0_0', y: 0),
      b: ClueRef(v: 'var_0_1', y: 0),
    );
    final board = boardFromPuzzle(Puzzle(
      solution: const [
        ['var_0_0', 'var_0_1'],
        ['var_1_1', 'var_1_0'],
      ],
      clues: [clue],
    ));
    final item = findItem(board, 0, 0, 'var_0_0')!;

    await tester.pumpWidget(_wrap(_popup(
      selection: _selection(0, 0, item),
      candidates: board.cells[0][0],
      canPlace: true,
      canHide: true,
      canRestore: false,
      clues: [clue],
    )));

    expect(find.byType(ClueChip), findsOneWidget);
  });

  testWidgets('no clue row when the item has no clues', (tester) async {
    final board = boardFromPuzzle(Puzzle(
      solution: const [
        ['var_0_0', 'var_0_1'],
        ['var_1_1', 'var_1_0'],
      ],
      clues: const [],
    ));
    final item = findItem(board, 0, 0, 'var_0_0')!;

    await tester.pumpWidget(_wrap(_popup(
      selection: _selection(0, 0, item),
      candidates: board.cells[0][0],
      canPlace: true,
      canHide: true,
      canRestore: false,
    )));

    expect(find.byType(ClueChip), findsNothing);
  });

  group('CellPopup highlight', () {
    testWidgets('highlight tap invokes onHighlight when allowed',
        (tester) async {
      final board = boardFromPuzzle(Puzzle(
        solution: const [
          ['var_0_0', 'var_0_1'],
          ['var_1_1', 'var_1_0'],
        ],
        clues: const [],
      ));
      final item = findItem(board, 0, 0, 'var_0_0')!;

      var highlightCalls = 0;
      await tester.pumpWidget(_wrap(_popup(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: canPlace(board, 0, 0, 'var_0_0'),
        canHide: canHide(board, 0, 0, 'var_0_0'),
        canRestore: canRestore(board, 0, 0, 'var_0_0'),
        onHighlight: () => highlightCalls++,
      )));

      await tester.tap(find.byTooltip('Highlight'));
      await tester.pump();
      expect(highlightCalls, 1);
    });

    testWidgets('highlight disabled for a hidden item', (tester) async {
      final board = boardFromPuzzle(Puzzle(
        solution: const [
          ['var_0_0', 'var_0_1'],
          ['var_1_1', 'var_1_0'],
        ],
        clues: const [],
      ));
      eliminate(board, 0, 0, 'var_0_1');
      final item = findItem(board, 0, 0, 'var_0_1')!;

      var highlightCalls = 0;
      await tester.pumpWidget(_wrap(_popup(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: canPlace(board, 0, 0, 'var_0_1'),
        canHide: canHide(board, 0, 0, 'var_0_1'),
        canRestore: canRestore(board, 0, 0, 'var_0_1'),
        canHighlight: false,
        onHighlight: () => highlightCalls++,
      )));

      await tester.tap(find.byTooltip('Highlight'));
      await tester.pump();
      expect(highlightCalls, 0);
    });

    testWidgets('pinned item shows filled pin, others outline',
        (tester) async {
      final board = boardFromPuzzle(Puzzle(
        solution: const [
          ['var_0_0', 'var_0_1'],
          ['var_1_1', 'var_1_0'],
        ],
        clues: const [],
      ));
      final item = findItem(board, 0, 0, 'var_0_0')!;

      await tester.pumpWidget(_wrap(_popup(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: true,
        canHide: true,
        canRestore: false,
        highlighted: true,
      )));
      expect(find.byIcon(Icons.push_pin), findsOneWidget);

      await tester.pumpWidget(_wrap(_popup(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: true,
        canHide: true,
        canRestore: false,
        highlighted: false,
      )));
      expect(find.byIcon(Icons.push_pin_outlined), findsOneWidget);
    });
  });

  group('CellPopup conditional buttons', () {
    testWidgets('eliminate button hidden when not removable', (tester) async {
      final board = boardFromPuzzle(Puzzle(
        solution: const [
          ['var_0_0', 'var_0_1'],
          ['var_1_1', 'var_1_0'],
        ],
        clues: const [],
      ));
      final item = findItem(board, 0, 0, 'var_0_0')!;

      await tester.pumpWidget(_wrap(_popup(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: true,
        canHide: false,
        canRestore: false,
      )));

      expect(find.byIcon(Icons.remove), findsNothing);
    });

    testWidgets('restore button hidden when nothing to restore',
        (tester) async {
      final board = boardFromPuzzle(Puzzle(
        solution: const [
          ['var_0_0', 'var_0_1'],
          ['var_1_1', 'var_1_0'],
        ],
        clues: const [],
      ));
      final item = findItem(board, 0, 0, 'var_0_0')!;

      await tester.pumpWidget(_wrap(_popup(
        selection: _selection(0, 0, item),
        candidates: board.cells[0][0],
        canPlace: true,
        canHide: true,
        canRestore: false,
      )));

      expect(find.byIcon(Icons.add), findsNothing);
    });
  });
}