import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:consistency/providers/game_provider.dart';
import 'package:consistency/services/progress_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saved board is restored through the same format as toProgressJson', () async {
    await ProgressService.instance.init();

    const pack = 1, grid = 0, puzzleIndex = 3;
    final provider = GameProvider();
    await provider.init();
    await provider.loadPuzzle(pack, grid, puzzleIndex);
    expect(provider.error, isNull);
    expect(provider.board, isNotNull);

    final board = provider.board!;

    // Simulate partial progress: hide the last item of cell (0,0).
    board.cells[0][0].last.hidden = true;
    final progress = board.toProgressJson();
    await ProgressService.instance.saveBoard(pack, grid, puzzleIndex, progress);

    final reloaded = GameProvider();
    await reloaded.init();
    await reloaded.loadPuzzle(pack, grid, puzzleIndex);
    expect(reloaded.error, isNull, reason: 'reopening a saved puzzle must not crash');
    expect(reloaded.board, isNotNull);
    expect(reloaded.board!.cells[0][0].last.hidden, isTrue);
  });

  test('corrupt saved board falls back to a fresh puzzle instead of erroring', () async {
    await ProgressService.instance.init();

    const pack = 1, grid = 0, puzzleIndex = 3;
    final garbage = jsonEncode([
      ['not', 'the', 'expected', 'shape'],
    ]);
    await (await SharedPreferences.getInstance()).setString(
      ProgressService.boardKey(pack, grid, puzzleIndex),
      garbage,
    );

    final provider = GameProvider();
    await provider.init();
    await provider.loadPuzzle(pack, grid, puzzleIndex);
    expect(provider.error, isNull);
    expect(provider.board, isNotNull);
    expect(
      await ProgressService.instance.getBoard(pack, grid, puzzleIndex),
      isNull,
      reason: 'corrupt save should be removed',
    );
  });
}