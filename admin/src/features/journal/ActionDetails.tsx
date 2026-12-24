import type { ReactNode } from 'react';
import { Badge } from '../../core/ui/Badge';
import { Facts } from '../../core/ui/Facts';
import { formatTime } from '../../core/ui/format';
import { Loaded } from '../../core/ui/Loaded';
import { PersonLink } from '../../core/ui/PersonLink';
import type { Booking } from '../bookings/booking';
import { BookingDetails } from '../bookings/BookingDetails';
import type { RideRequest } from '../rideRequests/rideRequest';
import { RideRequestDetails } from '../rideRequests/RideRequestDetails';
import { describeChange } from '../settings/setting';
import type { Trip } from '../trips/trip';
import { TripDetails } from '../trips/TripDetails';
import { type ActionKind, ACTIONS, type AdminAction } from './adminAction';

/** Qolgan amallar odamning o'ziga tegishli, u havola orqali ochiladi. */
const TARGETS: Partial<Record<ActionKind, (id: string) => ReactNode>> = {
  TRIP_CANCELLED: (id) => (
    <Loaded<Trip>
      path={`/api/v1/admin/trips/${id}`}
      render={(trip) => <TripDetails trip={trip} />}
    />
  ),
  RIDE_REQUEST_CANCELLED: (id) => (
    <Loaded<RideRequest>
      path={`/api/v1/admin/ride-requests/${id}`}
      render={(request) => <RideRequestDetails rideRequest={request} />}
    />
  ),
  BOOKING_CANCELLED: (id) => (
    <Loaded<Booking>
      path={`/api/v1/admin/bookings/${id}`}
      render={(booking) => <BookingDetails booking={booking} />}
    />
  ),
};

export function ActionDetails({ action: entry }: { action: AdminAction }) {
  const target = entry.targetId && TARGETS[entry.action]?.(entry.targetId);
  return (
    <>
      <Facts
        items={{
          Amal: <Badge {...ACTIONS[entry.action]} />,
          Administrator: <PersonLink person={entry.admin} />,
          'Kimga nisbatan': entry.person && <PersonLink person={entry.person} />,
          "O'zgarish": entry.change && describeChange(entry.change),
          Sababi: entry.reason,
          Vaqti: formatTime(entry.createdAt),
        }}
      />
      {target && <h3>Nima ustida bajarilgan</h3>}
      {target}
    </>
  );
}
