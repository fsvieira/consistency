import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/main.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/providers/game_provider.dart';
import 'package:consistency/screens/pack_screen.dart';
import 'package:consistency/screens/settings_screen.dart';
import 'package:consistency/services/progress_service.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/clue_bar.dart';
import 'package:consistency/widgets/clue_chip.dart';
import 'package:consistency/widgets/game_scaffold.dart';
import 'package:consistency/widgets/item_tile.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: buildLightTheme(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

void main() {
  testWidgets('GameScaffold builds with gradient and appBar', (tester) async {
    await tester.pumpWidget(_wrap(
      GameScaffold(
        appBar: AppBar(title: const Text('Title')),
        body: const SizedBox(),
      ),
    ));
    expect(find.text('Title'), findsOneWidget);
  });

  testWidgets('ItemTile renders image with fallback tile', (tester) async {
    await tester.pumpWidget(_wrap(const SizedBox(
      width: 64,
      height: 64,
      child: ItemTile(v: 'var_1_2'),
    )));
    expect(find.byType(ItemTile), findsOneWidget);
  });

  testWidgets('ClueChip maps each rule type to glyphs', (tester) async {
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
    await tester.pumpWidget(_wrap(Row(
      children: [
        for (var i = 0; i < clues.length; i++) ClueChip(clue: clues[i], index: i),
      ],
    )));
    for (final clue in clues) {
      if (clue.b != null) {
        expect(find.byType(ItemTile).evaluate().length, greaterThanOrEqualTo(2));
      }
    }
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
    expect(find.byIcon(Icons.more_horiz), findsNWidgets(2));
  });

  testWidgets('ClueBar shows a single segment with counters and no F segment',
      (tester) async {
    await tester.pumpWidget(_wrap(SizedBox(
      height: 300,
      child: ClueBar(
        cluesA: const [],
        cluesB: const [],
        progress: 42,
      ),
    )));
    expect(find.text('To check (0)'), findsOneWidget);
    expect(find.textContaining('Checked'), findsNothing);
    expect(find.text('All clues checked! Move one back if you still need '
        'it.'), findsOneWidget);
    expect(find.text('42%'), findsOneWidget);
    expect(find.text('F'), findsNothing);
  });

  testWidgets('SettingsScreen renders settings card', (tester) async {
    await tester.pumpWidget(_wrap(ChangeNotifierProvider(
      create: (_) => GameProvider(),
      child: const SettingsScreen(),
    )));
    expect(find.text('Sounds'), findsOneWidget);
    expect(find.text('Background music'), findsOneWidget);
  });

  group('resolveAppLocale', () {
    final supported = AppLocalizations.supportedLocales;

    test('pt-PT resolves to pt', () {
      expect(resolveAppLocale(const Locale('pt', 'PT'), supported),
          const Locale('pt'));
    });

    test('fr-FR resolves to en', () {
      expect(resolveAppLocale(const Locale('fr', 'FR'), supported),
          const Locale('en'));
    });

    test('en-US resolves to en', () {
      expect(resolveAppLocale(const Locale('en', 'US'), supported),
          const Locale('en'));
    });

    test('null locale resolves to en', () {
      expect(resolveAppLocale(null, supported), const Locale('en'));
    });
  });

  group('PackScreen progress refresh', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('reloads pack entries after returning from a puzzle',
        (tester) async {
      await ProgressService.instance.init();
      // Open the pack screen via the go_router so that pushing the puzzle
      // route and popping back exercise the real refresh path used when a
      // puzzle is won.
      final router = GoRouter(
        initialLocation: '/pack/0',
        routes: [
          GoRoute(
            path: '/pack/:packIndex',
            builder: (context, state) => const PackScreen(packIndex: 0),
          ),
          // Stub puzzle route that immediately pops back, mimicking the
          // automatic return after a win.
          GoRoute(
            path: '/puzzle/:packIndex/:gridIndex/:puzzleIndex',
            builder: (context, state) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => context.pop(),
                  child: const Text('Return'),
                ),
              ),
            ),
          ),
        ],
      );

      // Real asset I/O is async, so the whole navigation flow runs inside
      // runAsync.
      await tester.runAsync(() async {
        await tester.pumpWidget(_routerWrap(router));
        // Wait until the pack (large asset) is loaded and the first grid tile
        // is rendered.
        // Wait until the pack (large asset) is loaded and the first grid tile
        // is rendered. RunAsync pumps alone don't advance the real asset I/O,
        // so wait wall-clock in between.
        for (var i = 0; i < 120; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          await Future<void>.delayed(const Duration(milliseconds: 100));
          if (find.text('4×4 grid').evaluate().isNotEmpty) break;
        }

        // Mark puzzle 0 of grid 0 of pack 0 as won.
        await ProgressService.instance.setProgress(0, 0, 0, 100);
        await ProgressService.instance.removeBoard(0, 0, 0);

        // Expand the first grid (4x4) and tap its first puzzle.
        await tester.tap(find.text('4×4 grid'));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        await tester.ensureVisible(find.text('Puzzle 1'));
        await tester.pump(const Duration(milliseconds: 100));
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.tap(find.text('Puzzle 1'));
        await tester.pump(const Duration(milliseconds: 100));
        await Future<void>.delayed(const Duration(milliseconds: 100));
        // Let the push animation of the stub puzzle route settle before
        // looking for its Return button.
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          await Future<void>.delayed(const Duration(milliseconds: 50));
          if (find.text('Return').evaluate().isNotEmpty) break;
        }

        // On the stub puzzle screen, press Return to pop back to the list.
        await tester.tap(find.text('Return'));
        await tester.pump(const Duration(milliseconds: 100));
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });

      // The list must now show the won puzzle as complete.
      expect(find.byIcon(Icons.check_circle), findsWidgets);
    });
  });
}

Widget _routerWrap(GoRouter router) => MaterialApp.router(
      theme: buildLightTheme(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );