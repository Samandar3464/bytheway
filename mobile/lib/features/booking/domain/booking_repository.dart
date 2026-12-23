import 'approach.dart';
import 'booking.dart';

abstract interface class BookingRepository {
  Future<List<Booking>> loadBookings();
  Future<void> cancel(String bookingId);
  Future<void> mark(String bookingId, RideMark mark);
  Future<Approach> loadApproach(String bookingId);
}
