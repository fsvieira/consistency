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
}