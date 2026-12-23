import 'complaint_reason.dart';
import 'rating_summary.dart';

abstract interface class FeedbackRepository {
  Future<void> rate(
    String bookingId, {
    required int score,
    required String comment,
  });

  Future<void> complain(
    String bookingId, {
    required ComplaintReason reason,
    required String comment,
  });

  /// Kelishuv bo'yicha foydalanuvchi qo'ygan ball.
  Future<Map<String, int>> loadGiven(List<String> bookingIds);

  /// Hali baholanmagan bo'lsa, `null`.
  Future<RatingSummary?> loadMine();
}
