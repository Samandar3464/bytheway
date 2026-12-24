import { type ReactNode, useState } from 'react';
import { EmbeddedTable } from '../../core/ui/EmbeddedTable';
import type { Booking } from '../bookings/booking';
import { bookingTable } from '../bookings/bookingTable';
import type { Complaint } from '../complaints/complaint';
import { complaintTable } from '../complaints/complaintTable';
import type { AdminAction } from '../journal/adminAction';
import { journalTable, OWN_JOURNAL_COLUMNS } from '../journal/journalTable';
import type { Rating } from '../ratings/rating';
import { ratingTable, RECEIVED_COLUMNS } from '../ratings/ratingTable';
import type { RideRequest } from '../rideRequests/rideRequest';
import { OWN_REQUEST_COLUMNS, rideRequestTable } from '../rideRequests/rideRequestTable';
import type { Trip } from '../trips/trip';
import { OWN_TRIP_COLUMNS, tripTable } from '../trips/tripTable';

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
    <EmbeddedTable<Rating>
      {...ratingTable}
      path={`/api/v1/admin/users/${userId}/ratings`}
      params={{}}
      emptyText="Hali baholanmagan."
      columns={RECEIVED_COLUMNS}
    />
  ),
  Jurnal: (personId) => (
    <EmbeddedTable<AdminAction>
      {...journalTable}
      columns={OWN_JOURNAL_COLUMNS}
      params={{ personId }}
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
