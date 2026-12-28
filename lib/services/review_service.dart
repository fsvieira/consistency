import 'package:in_app_review/in_app_review.dart';
import 'package:consistency/services/progress_service.dart';

/// Requests an in-app review exactly once, when the player reaches a
/// configured win count. A persisted flag prevents repeat requests.
class ReviewService {
  ReviewService._internal();
  static final ReviewService instance = ReviewService._internal();

  static const int minWinsForReview = 5;

  static bool shouldRequestReview(int wins, bool alreadyAsked) =>
      wins >= minWinsForReview && !alreadyAsked;

  Future<void> maybeRequestReview() async {
    final wins = await ProgressService.instance.getTotalWins();
    final alreadyAsked = await ProgressService.instance.getReviewAsked();
    if (!shouldRequestReview(wins, alreadyAsked)) return;
    // Set the flag immediately so the request is never repeated, even if the
    // system dialog does not appear (Play Store quota is handled by the OS).
    await ProgressService.instance.setReviewAsked(true);
    await InAppReview.instance.requestReview();
  }
}