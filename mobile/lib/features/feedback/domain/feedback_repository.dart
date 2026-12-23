import 'rating_summary.dart';

abstract interface class FeedbackRepository {
  Future<void> rate(
    String bookingId, {
    required int score,
    required String comment,
  });

  /// Kelishuv bo'yicha foydalanuvchi qo'ygan ball.
  Future<Map<String, int>> loadGiven(List<String> bookingIds);

  /// Hali baholanmagan bo'lsa, `null`.
  Future<RatingSummary?> loadMine();
}
