import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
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

  testWidgets('ClueBar shows F empty hint when nothing selected', (tester) async {
    await tester.pumpWidget(_wrap(SizedBox(
      height: 300,
      child: ClueBar(
        show: 'F',
        onShowChanged: (_) {},
        clues: const [],
        selectedV: null,
        progress: 42,
      ),
    )));
    expect(
      find.text('Selecciona um item do tabuleiro'),
      findsOneWidget,
    );
    expect(find.text('42%'), findsOneWidget);
  });

  testWidgets('SettingsScreen renders settings card', (tester) async {
    await tester.pumpWidget(_wrap(ChangeNotifierProvider(
      create: (_) => GameProvider(),
      child: const SettingsScreen(),
    )));
    expect(find.text('Sounds'), findsOneWidget);
    expect(find.text('Background music'), findsOneWidget);
  });
}