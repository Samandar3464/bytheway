import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../booking/domain/booking.dart';
import '../../booking/presentation/bookings_view_model.dart';
import '../data/api_feedback_repository.dart';
import '../domain/rating_summary.dart';

/// Tugagan safarlarga foydalanuvchi qo'ygan ballar.
class GivenRatingsViewModel extends AsyncNotifier<Map<String, int>> {
  @override
  Future<Map<String, int>> build() async {
    final bookings = await ref.watch(bookingsProvider.future);
    final completed = [
      for (final booking in bookings)
        if (booking.status == BookingStatus.completed) booking.id,
    ];
    if (completed.isEmpty) return const {};
    return ref.watch(feedbackRepositoryProvider).loadGiven(completed);
  }

  Future<void> rate(
    String bookingId, {
    required int score,
    required String comment,
  }) async {
    await ref
        .read(feedbackRepositoryProvider)
        .rate(bookingId, score: score, comment: comment);
    if (ref.mounted) ref.invalidateSelf();
  }
}

final givenRatingsProvider =
    AsyncNotifierProvider.autoDispose<GivenRatingsViewModel, Map<String, int>>(
      GivenRatingsViewModel.new,
    );

final myRatingProvider = FutureProvider.autoDispose<RatingSummary?>(
  (ref) => ref.watch(feedbackRepositoryProvider).loadMine(),
);
