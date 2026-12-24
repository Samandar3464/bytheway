import { CancelAction } from '../../core/ui/CancelAction';
import { OfferHistory } from '../offers/OfferHistory';
import type { Booking } from './booking';
import { BookingFacts } from './BookingFacts';

export function BookingDetails({ booking }: { booking: Booking }) {
  return (
    <>
      <BookingFacts booking={booking} />
      <h3>Narx qanday kelishilgan</h3>
      <OfferHistory params={{ tripId: booking.tripId, rideRequestId: booking.rideRequestId }} />
      {booking.status === 'ACCEPTED' && (
        <CancelAction
          text="Kelishuvni bekor qilish"
          title="Kelishuvni bekor qilish"
          label="Sababi. Haydovchi va yo'lovchiga xabar boradi, sabab jurnalda qoladi"
          path={`/api/v1/admin/bookings/${booking.id}/cancel`}
        />
      )}
    </>
  );
}
