import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/clue_bar.dart';
import 'package:consistency/widgets/clue_chip.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: buildLightTheme(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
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

    testWidgets('F segment is gone; A and B segments exist', (tester) async {
      await tester.pumpWidget(_wrap(ClueBar(
        show: 'A',
        onShowChanged: (_) {},
        clues: const [],
        progress: 42,
        onClueTap: (_) {},
      )));
      expect(find.text('F'), findsNothing);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
    });
  });
}