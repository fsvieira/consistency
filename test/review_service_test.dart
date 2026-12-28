import 'package:flutter_test/flutter_test.dart';
import 'package:consistency/services/review_service.dart';

void main() {
  group('ReviewService gates', () {
    test('shouldRequestReview blocks below threshold', () {
      expect(ReviewService.shouldRequestReview(0, false), isFalse);
      expect(ReviewService.shouldRequestReview(4, false), isFalse);
    });

    test('shouldRequestReview allows at 5 wins when not asked', () {
      expect(ReviewService.shouldRequestReview(5, false), isTrue);
    });

    test('shouldRequestReview never repeats once asked', () {
      expect(ReviewService.shouldRequestReview(5, true), isFalse);
      expect(ReviewService.shouldRequestReview(6, true), isFalse);
      expect(ReviewService.shouldRequestReview(10, true), isFalse);
    });
  });
}