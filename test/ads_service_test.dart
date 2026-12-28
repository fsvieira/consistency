import 'package:flutter_test/flutter_test.dart';
import 'package:consistency/services/ads_service.dart';

void main() {
  group('AdsService gates', () {
    test('shouldShowAdOnWin blocks below threshold', () {
      expect(AdsService.shouldShowAdOnWin(0), isFalse);
      expect(AdsService.shouldShowAdOnWin(1), isFalse);
      expect(AdsService.shouldShowAdOnWin(2), isFalse);
    });

    test('shouldShowAdOnWin allows from win 3 onward', () {
      expect(AdsService.shouldShowAdOnWin(3), isTrue);
      expect(AdsService.shouldShowAdOnWin(4), isTrue);
      expect(AdsService.shouldShowAdOnWin(10), isTrue);
    });

    test('shouldShowAdOnRestart blocks below threshold', () {
      expect(AdsService.shouldShowAdOnRestart(0), isFalse);
      expect(AdsService.shouldShowAdOnRestart(1), isFalse);
    });

    test('shouldShowAdOnRestart allows from 2 wins onward', () {
      expect(AdsService.shouldShowAdOnRestart(2), isTrue);
      expect(AdsService.shouldShowAdOnRestart(5), isTrue);
    });
  });
}