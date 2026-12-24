import { PlaceName } from '../../core/map/PlaceName';
import { Badge } from '../../core/ui/Badge';
import { CancelAction } from '../../core/ui/CancelAction';
import { EmbeddedTable } from '../../core/ui/EmbeddedTable';
import { Facts } from '../../core/ui/Facts';
import { formatTime } from '../../core/ui/format';
import type { Column } from '../../core/ui/PagedTable';
import { PersonLink } from '../../core/ui/PersonLink';
import { Price } from '../../core/ui/Price';
import { type Booking, BOOKING_STATUSES } from '../bookings/booking';
import { OfferHistory } from '../offers/OfferHistory';
import { type Trip, TRIP_STATUSES } from './trip';

const METERS_IN_KM = 1000;

const PASSENGERS: Column<Booking>[] = [
  { title: "Yo'lovchi", render: ({ passenger }) => <PersonLink person={passenger} /> },
  { title: 'Kishi', render: ({ partySize }) => partySize },
  { title: 'Narx', render: ({ pricePerPerson }) => <Price soums={pricePerPerson} /> },
  { title: 'Holati', render: ({ status }) => <Badge {...BOOKING_STATUSES[status]} /> },
];

export function TripDetails({ trip: { trip, driver, vehicle, createdAt } }: { trip: Trip }) {
  return (
    <>
      <Facts
        items={{
          Holati: <Badge {...TRIP_STATUSES[trip.status]} />,
          Haydovchi: <PersonLink person={driver} />,
          Mashina: (
            <>
              {vehicle.model}, {vehicle.color} <span className="mono">{vehicle.plate}</span>
            </>
          ),
          Qayerdan: <PlaceName point={trip.start} />,
          Qayerga: <PlaceName point={trip.end} />,
          "Yo'l": `${(trip.distanceMeters / METERS_IN_KM).toFixed(1)} km`,
          Radius: `${trip.radiusKm} km`,
          "O'rinlar": trip.seats,
          'Kishi boshiga narx': <Price soums={trip.pricePerPerson} />,
          "E'lon qilingan": formatTime(createdAt),
        }}
      />
      <h3>Yo'lovchilar</h3>
      <EmbeddedTable<Booking>
        path="/api/v1/admin/bookings"
        params={{ tripId: trip.id }}
        emptyText="Hali hech kim bilan kelishilmagan."
        columns={PASSENGERS}
        idOf={({ id }) => id}
      />
      <h3>Narx takliflari</h3>
      <OfferHistory params={{ tripId: trip.id }} />
      {(trip.status === 'PLANNED' || trip.status === 'ACTIVE') && (
        <CancelAction
          text="Safarni bekor qilish"
          title={`${driver.name}: safarni bekor qilish`}
          label="Sababi. Haydovchi va kelishgan yo'lovchilarga xabar boradi, sabab jurnalda qoladi"
          path={`/api/v1/admin/trips/${trip.id}/cancel`}
        />
      )}
    </>
  );
}
