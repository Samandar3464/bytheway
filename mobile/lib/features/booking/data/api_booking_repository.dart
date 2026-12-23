import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/approach.dart';
import '../domain/booking.dart';
import '../domain/booking_repository.dart';

class ApiBookingRepository implements BookingRepository {
  const ApiBookingRepository(this._api);

  static const _path = '/api/v1/bookings';

  final ApiClient _api;

  @override
  Future<List<Booking>> loadBookings() => _api.getPage(_path, Booking.fromJson);

  @override
  Future<void> cancel(String bookingId) =>
      _api.post('$_path/$bookingId/cancel');

  @override
  Future<void> mark(String bookingId, RideMark mark) =>
      _api.post('$_path/$bookingId/${mark.action}');

  @override
  Future<Approach> loadApproach(String bookingId) async =>
      Approach.fromJson(await _api.get('$_path/$bookingId/approach'));
}

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => ApiBookingRepository(ref.watch(apiClientProvider)),
);
