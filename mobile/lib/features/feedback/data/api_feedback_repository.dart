import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/complaint_reason.dart';
import '../domain/feedback_repository.dart';
import '../domain/rating_summary.dart';

class ApiFeedbackRepository implements FeedbackRepository {
  const ApiFeedbackRepository(this._api);

  final ApiClient _api;

  @override
  Future<void> rate(
    String bookingId, {
    required int score,
    required String comment,
  }) => _api.post('/api/v1/bookings/$bookingId/rating', {
    'score': score,
    'comment': comment,
  });

  @override
  Future<void> complain(
    String bookingId, {
    required ComplaintReason reason,
    required String comment,
  }) => _api.post('/api/v1/bookings/$bookingId/complaint', {
    'reason': reason.code,
    'comment': comment,
  });

  @override
  Future<Map<String, int>> loadGiven(List<String> bookingIds) async {
    final given = await _api.get(
      '/api/v1/ratings/given?bookingIds=${bookingIds.join(',')}',
    );
    return {
      for (final item in given['items'] as List)
        (item as Map<String, dynamic>)['bookingId'] as String:
            item['score'] as int,
    };
  }

  @override
  Future<RatingSummary?> loadMine() async {
    final mine = await _api.get('/api/v1/ratings/mine');
    final rating = mine['rating'] as Map<String, dynamic>?;
    return rating == null ? null : RatingSummary.fromJson(rating);
  }
}

final feedbackRepositoryProvider = Provider<FeedbackRepository>(
  (ref) => ApiFeedbackRepository(ref.watch(apiClientProvider)),
);
