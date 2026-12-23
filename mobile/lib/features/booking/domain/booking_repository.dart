import 'booking.dart';

abstract interface class BookingRepository {
  Future<List<Booking>> loadBookings();
  Future<void> cancel(String bookingId);
}
