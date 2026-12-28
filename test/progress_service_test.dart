import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:consistency/services/progress_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('total wins', () {
    test('starts at zero', () async {
      await ProgressService.instance.init();
      expect(await ProgressService.instance.getTotalWins(), 0);
    });

    test('incrementTotalWins returns the new value', () async {
      await ProgressService.instance.init();
      expect(await ProgressService.instance.incrementTotalWins(), 1);
      expect(await ProgressService.instance.incrementTotalWins(), 2);
      expect(await ProgressService.instance.getTotalWins(), 2);
    });
  });

  group('review asked flag', () {
    test('defaults to false', () async {
      await ProgressService.instance.init();
      expect(await ProgressService.instance.getReviewAsked(), isFalse);
    });

    test('setReviewAsked persists the value', () async {
      await ProgressService.instance.init();
      await ProgressService.instance.setReviewAsked(true);
      expect(await ProgressService.instance.getReviewAsked(), isTrue);
      await ProgressService.instance.setReviewAsked(false);
      expect(await ProgressService.instance.getReviewAsked(), isFalse);
    });
  });

  group('board decode', () {
    test('decodeBoard restores a typed board without crashing', () {
      final json = jsonEncode([
        [
          [
            {'v': 'var_0_0', 'x': 0, 'y': 0, 'hidden': false},
            {'v': 'var_0_1', 'x': 0, 'y': 0, 'hidden': true},
          ],
        ],
        [
          [
            {'v': 'var_1_0', 'x': 1, 'y': 1, 'hidden': false},
          ],
        ],
      ]);
      final decoded = ProgressService.decodeBoard(json);
      expect(decoded, isA<List<List<List<Map<String, dynamic>>>>>());
      expect(decoded[0][0][0]['v'], 'var_0_0');
      expect(decoded[1][0][0]['hidden'], isFalse);
    });
  });
}