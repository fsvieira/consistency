import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/clue_bar.dart';
import 'package:consistency/widgets/clue_chip.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: buildLightTheme(),
      home: Scaffold(body: SizedBox(height: 300, child: child)),
    );

void main() {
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