import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/providers/game_provider.dart';
import 'package:consistency/screens/puzzle_screen.dart';
import 'package:consistency/services/progress_service.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/clue_bar.dart';
import 'package:consistency/widgets/clue_chip.dart';
import 'package:consistency/widgets/clue_legend.dart';
import 'package:consistency/widgets/clue_meaning_card.dart';
import 'package:consistency/widgets/intro_coachmarks.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: buildLightTheme(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('IntroCoachMarks', () {
    testWidgets('shows the first card, OK advances, third OK calls onDone',
        (tester) async {
      final boardKey = GlobalKey();
      final clueKey = GlobalKey();
      var done = 0;
      await tester.pumpWidget(_wrap(Stack(
        children: [
          Positioned(
            top: 100,
            left: 20,
            child: Container(
              key: boardKey,
              width: 200,
              height: 200,
              color: Colors.red,
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: Container(
              key: clueKey,
              width: 280,
              height: 120,
              color: Colors.blue,
            ),
          ),
          Positioned.fill(
            child: IntroCoachMarks(
              boardKey: boardKey,
              clueBarKey: clueKey,
              onDone: () => done++,
            ),
          ),
        ],
      )));

      expect(find.text('The board'), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);

      await tester.tap(find.text('OK'));
      await tester.pump();
      expect(find.text('A and B lists'), findsOneWidget);
      expect(find.text('2/3'), findsOneWidget);

      await tester.tap(find.text('OK'));
      await tester.pump();
      expect(find.text('Help'), findsOneWidget);
      expect(find.text('3/3'), findsOneWidget);

      await tester.tap(find.text('OK'));
      await tester.pump();
      expect(done, 1);
    });
  });

  group('ClueMeaningCard', () {
    testWidgets('renders the correct translation segment for each clue type',
        (tester) async {
      final clues = [
        Clue(
          type: 'immediately to the left of',
          a: ClueRef(v: 'var_0_1', y: 0),
          b: ClueRef(v: 'var_0_2', y: 0),
        ),
        Clue(
          type: 'next to',
          a: ClueRef(v: 'var_0_1', y: 0),
          b: ClueRef(v: 'var_0_2', y: 0),
        ),
        Clue(
          type: 'same position as',
          a: ClueRef(v: 'var_0_1', y: 0),
          b: ClueRef(v: 'var_1_1', y: 1),
        ),
        Clue(type: 'middle', a: ClueRef(v: 'var_3_4', y: 3)),
      ];
      final expected = [
        'is immediately to the left of',
        'is next to',
        'is in the same column as',
        'is in one of the middle columns of its group',
      ];

      for (var i = 0; i < clues.length; i++) {
        await tester.pumpWidget(_wrap(
          Scaffold(body: Center(child: ClueMeaningCard(clue: clues[i]))),
        ));
        expect(find.text('What does this clue mean?'), findsOneWidget);
        expect(find.text(expected[i]), findsOneWidget);
        expect(find.byType(ClueChip), findsOneWidget);
      }
    });
  });

  group('ClueBar help mode', () {
    testWidgets('in help mode a chip tap explains instead of moving',
        (tester) async {
      final clue = Clue(
        type: 'immediately to the left of',
        a: ClueRef(v: 'var_0_1', y: 0),
        b: ClueRef(v: 'var_0_2', y: 0),
      );
      Clue? explained;
      var moved = 0;
      await tester.pumpWidget(_wrap(Scaffold(
        body: SizedBox(
          height: 300,
          child: ClueBar(
            show: 'A',
            onShowChanged: (_) {},
            clues: [clue],
            progress: 10,
            helpMode: true,
            onClueTap: (_) => moved++,
            onClueExplain: (c) => explained = c,
          ),
        ),
      )));

      await tester.tap(find.byType(ClueChip));
      await tester.pump();
      expect(explained, same(clue));
      expect(moved, 0);
    });

    testWidgets('outside help mode a chip tap still moves the clue',
        (tester) async {
      final clue = Clue(
        type: 'immediately to the left of',
        a: ClueRef(v: 'var_0_1', y: 0),
        b: ClueRef(v: 'var_0_2', y: 0),
      );
      Clue? explained;
      var moved = 0;
      await tester.pumpWidget(_wrap(Scaffold(
        body: SizedBox(
          height: 300,
          child: ClueBar(
            show: 'A',
            onShowChanged: (_) {},
            clues: [clue],
            progress: 10,
            onClueTap: (c) => moved++,
            onClueExplain: (c) => explained = c,
          ),
        ),
      )));

      await tester.tap(find.byType(ClueChip));
      await tester.pump();
      expect(moved, 1);
      expect(explained, isNull);
    });
  });

  group('ClueLegend', () {
    testWidgets('lists the four clue rules with their meanings',
        (tester) async {
      await tester.pumpWidget(_wrap(
        Scaffold(body: Center(child: const ClueLegend())),
      ));
      expect(find.text('What do the clues mean?'), findsOneWidget);
      expect(find.text('is immediately to the left of'), findsOneWidget);
      expect(find.text('is next to'), findsOneWidget);
      expect(find.text('is in the same column as'), findsOneWidget);
      expect(find.text('is in one of the middle columns of its group'),
          findsOneWidget);
    });
  });

  group('PuzzleScreen intro', () {
    testWidgets(
        'shows the intro on first open, hides it and persists after onDone',
        (tester) async {
      await ProgressService.instance.init();
      final game = GameProvider();
      // Puzzle assets are loaded with real async I/O, so the whole flow runs
      // inside runAsync.
      await tester.runAsync(() async {
        await tester.pumpWidget(_puzzleScreen(game));
        await tester.pump(const Duration(milliseconds: 100));
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('The board'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('A and B lists'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Help'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pump(const Duration(milliseconds: 100));
      });
      expect(find.text('The board'), findsNothing);
      expect(game.settings['intro'], true);
    });
  });
}

Widget _puzzleScreen(GameProvider game) => _wrap(
      ChangeNotifierProvider.value(
        value: game,
        child: const PuzzleScreen(packIndex: 0, gridIndex: 0, puzzleIndex: 0),
      ),
    );