import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/main.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/providers/game_provider.dart';
import 'package:consistency/screens/settings_screen.dart';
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

  testWidgets('ClueBar shows empty hint and no F segment', (tester) async {
    await tester.pumpWidget(_wrap(SizedBox(
      height: 300,
      child: ClueBar(
        show: 'A',
        onShowChanged: (_) {},
        clues: const [],
        progress: 42,
      ),
    )));
    expect(find.text('No clues here'), findsOneWidget);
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
}