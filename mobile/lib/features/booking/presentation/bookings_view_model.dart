import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api_booking_repository.dart';
import '../domain/booking.dart';

class BookingsViewModel extends AsyncNotifier<List<Booking>> {
  @override
  Future<List<Booking>> build() =>
      ref.watch(bookingRepositoryProvider).loadBookings();

  Future<void> cancel(String bookingId) async {
    await ref.read(bookingRepositoryProvider).cancel(bookingId);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> mark(String bookingId, RideMark mark) async {
    await ref.read(bookingRepositoryProvider).mark(bookingId, mark);
    if (ref.mounted) ref.invalidateSelf();
  }
}

final bookingsProvider =
    AsyncNotifierProvider.autoDispose<BookingsViewModel, List<Booking>>(
      BookingsViewModel.new,
    );
