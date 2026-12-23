import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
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
}

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => ApiBookingRepository(ref.watch(apiClientProvider)),
);
