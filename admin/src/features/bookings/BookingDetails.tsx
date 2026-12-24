import { OfferHistory } from '../offers/OfferHistory';
import type { Booking } from './booking';
import { BookingFacts } from './BookingFacts';

export function BookingDetails({ booking }: { booking: Booking }) {
  return (
    <>
      <BookingFacts booking={booking} />
      <h3>Narx qanday kelishilgan</h3>
      <OfferHistory params={{ tripId: booking.tripId, rideRequestId: booking.rideRequestId }} />
    </>
  );
}
