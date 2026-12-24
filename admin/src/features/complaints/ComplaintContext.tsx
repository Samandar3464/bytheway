import { useQuery } from '@tanstack/react-query';
import { getJson } from '../../core/api/client';
import type { Page } from '../../core/api/page';
import { ActionError } from '../../core/ui/ActionError';
import { Loaded } from '../../core/ui/Loaded';
import type { Booking } from '../bookings/booking';
import { BookingFacts } from '../bookings/BookingFacts';
import type { Complaint } from './complaint';

/** Qaror uchun kerak bo'ladigan ma'lumot: qaysi kelishuv va odam ustidan avval ham yozilganmi. */
export function ComplaintContext({ complaint }: { complaint: Complaint }) {
  const complaintsPath = `/api/v1/admin/users/${complaint.accused.id}/complaints?size=1`;
  const complaints = useQuery({
    queryKey: [complaintsPath],
    queryFn: () => getJson<Page<Complaint>>(complaintsPath),
  });

  return (
    <>
      {complaints.data && (
        <p>
          {complaint.accused.name} ustidan jami shikoyat: <strong>{complaints.data.total}</strong>
        </p>
      )}
      <h3>Qaysi kelishuv haqida</h3>
      <Loaded<Booking>
        path={`/api/v1/admin/bookings/${complaint.bookingId}`}
        render={(booking) => <BookingFacts booking={booking} />}
      />
      <ActionError error={complaints.error} />
    </>
  );
}
