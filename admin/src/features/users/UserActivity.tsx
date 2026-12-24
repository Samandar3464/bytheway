import { type ReactNode, useState } from 'react';
import { EmbeddedTable } from '../../core/ui/EmbeddedTable';
import { formatTime } from '../../core/ui/format';
import type { Column } from '../../core/ui/PagedTable';
import { PersonLink } from '../../core/ui/PersonLink';
import type { Booking } from '../bookings/booking';
import { bookingTable } from '../bookings/bookingTable';
import type { Complaint } from '../complaints/complaint';
import { complaintTable } from '../complaints/complaintTable';
import type { RideRequest } from '../rideRequests/rideRequest';
import { OWN_REQUEST_COLUMNS, rideRequestTable } from '../rideRequests/rideRequestTable';
import type { Trip } from '../trips/trip';
import { OWN_TRIP_COLUMNS, tripTable } from '../trips/tripTable';

interface ReceivedRating {
  bookingId: string;
  author: Complaint['author'];
  score: number;
  comment: string | null;
  createdAt: string;
}

const RATING_COLUMNS: Column<ReceivedRating>[] = [
  { title: 'Kim baholagan', render: ({ author }) => <PersonLink person={author} /> },
  {
    title: 'Baho',
    render: ({ score }) => (
      <>
        <span className="star">★</span> {score}
      </>
    ),
  },
  { title: 'Izoh', render: ({ comment }) => comment },
  { title: 'Vaqti', render: ({ createdAt }) => formatTime(createdAt) },
];

const TABS: Record<string, (userId: string) => ReactNode> = {
  Kelishuvlar: (userId) => <EmbeddedTable<Booking> {...bookingTable} params={{ userId }} />,
  Safarlari: (driverId) => (
    <EmbeddedTable<Trip> {...tripTable} columns={OWN_TRIP_COLUMNS} params={{ driverId }} />
  ),
  "Yo'lovchi e'lonlari": (passengerId) => (
    <EmbeddedTable<RideRequest>
      {...rideRequestTable}
      columns={OWN_REQUEST_COLUMNS}
      params={{ passengerId }}
    />
  ),
  'Ustidan shikoyatlar': (userId) => (
    <EmbeddedTable<Complaint>
      {...complaintTable}
      path={`/api/v1/admin/users/${userId}/complaints`}
      params={{}}
    />
  ),
  Baholar: (userId) => (
    <EmbeddedTable<ReceivedRating>
      path={`/api/v1/admin/users/${userId}/ratings`}
      params={{}}
      emptyText="Hali baholanmagan."
      columns={RATING_COLUMNS}
      idOf={({ bookingId, author }) => `${bookingId}-${author.id}`}
    />
  ),
};

export function UserActivity({ userId }: { userId: string }) {
  const [opened, setOpened] = useState('Kelishuvlar');
  return (
    <>
      <div className="segments" role="group" aria-label="Odamning yozuvlari">
        {Object.keys(TABS).map((title) => (
          <button key={title} aria-pressed={title === opened} onClick={() => setOpened(title)}>
            {title}
          </button>
        ))}
      </div>
      <div key={opened}>{TABS[opened]?.(userId)}</div>
    </>
  );
}
