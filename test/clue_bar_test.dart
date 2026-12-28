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

class _Harness extends StatefulWidget {
  final List<Clue> initialA;
  final List<Clue> initialB;
  const _Harness({required this.initialA, required this.initialB});

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late final List<Clue> a = List.of(widget.initialA);
  late final List<Clue> b = List.of(widget.initialB);

  void _move(Clue clue) {
    setState(() {
      if (a.remove(clue)) {
        b.add(clue);
      } else if (b.remove(clue)) {
        a.add(clue);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClueBar(
      cluesA: a,
      cluesB: b,
      progress: 10,
      onClueTap: _move,
    );
  }
}

void main() {
  final clue = Clue(
    type: 'immediately to the left of',
    a: ClueRef(v: 'var_0_1', y: 0),
    b: ClueRef(v: 'var_0_2', y: 0),
  );
  final clue2 = Clue(
    type: 'same position as',
    a: ClueRef(v: 'var_0_1', y: 0),
    b: ClueRef(v: 'var_1_1', y: 1),
  );

  group('ClueBar single visible list', () {
    testWidgets('shows only "To check" with counter while Checked is empty',
        (tester) async {
      await tester.pumpWidget(_wrap(_Harness(
        initialA: [clue, clue2],
        initialB: const [],
      )));

      expect(find.text('To check (2)'), findsOneWidget);
      expect(find.textContaining('Checked'), findsNothing);
      expect(find.byType(ClueChip), findsNWidgets(2));
      expect(find.text('F'), findsNothing);
    });

    testWidgets(
        'moving the last clue adds Checked segment and auto-switches the view',
        (tester) async {
      await tester.pumpWidget(_wrap(_Harness(
        initialA: [clue],
        initialB: const [],
      )));

      expect(find.text('To check (1)'), findsOneWidget);

      await tester.tap(find.byType(ClueChip));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1200));

      expect(find.text('To check (0)'), findsOneWidget);
      expect(find.text('Checked (1)'), findsOneWidget);
      // The moved chip is now shown in the auto-selected Checked list.
      expect(find.byType(ClueChip), findsOneWidget);
    });

    testWidgets(
        'Checked segment appears but the view stays put while To check has clues',
        (tester) async {
      await tester.pumpWidget(_wrap(_Harness(
        initialA: [clue, clue2],
        initialB: const [],
      )));

      await tester.tap(find.byType(ClueChip).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1200));

      expect(find.text('To check (1)'), findsOneWidget);
      expect(find.text('Checked (1)'), findsOneWidget);
      expect(find.byType(ClueChip), findsOneWidget);
    });
  });

  group('ClueBar onClueTap', () {
    testWidgets('chip tap reports the clue', (tester) async {
      Clue? tapped;
      await tester.pumpWidget(_wrap(ClueBar(
        cluesA: [clue],
        cluesB: const [],
        progress: 10,
        onClueTap: (c) => tapped = c,
      )));

      await tester.tap(find.byType(ClueChip));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1200));
      expect(tapped, same(clue));
    });
  });
}