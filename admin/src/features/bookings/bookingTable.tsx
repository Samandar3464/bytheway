import { Badge } from '../../core/ui/Badge';
import { formatTime } from '../../core/ui/format';
import type { Column } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { Price } from '../../core/ui/Price';
import { type Booking, BOOKING_STATUSES } from './booking';
import { BookingDetails } from './BookingDetails';

export const bookingTable = {
  path: '/api/v1/admin/bookings',
  emptyText: "Bunday kelishuv yo'q.",
  idOf: ({ id }: Booking) => id,
  details: {
    titleOf: ({ pickupAt }: Booking) => `Kelishuv, ${formatTime(pickupAt)}`,
    render: (booking: Booking) => <BookingDetails booking={booking} />,
  },
  columns: [
    { title: 'Haydovchi', render: ({ driver }) => <PersonLabel person={driver} /> },
    { title: "Yo'lovchi", render: ({ passenger }) => <PersonLabel person={passenger} /> },
    { title: 'Chiqish vaqti', render: ({ pickupAt }) => formatTime(pickupAt) },
    { title: 'Narx', render: ({ pricePerPerson }) => <Price soums={pricePerPerson} /> },
    { title: 'Holati', render: ({ status }) => <Badge {...BOOKING_STATUSES[status]} /> },
  ] satisfies Column<Booking>[],
};
