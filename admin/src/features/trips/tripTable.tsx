import { Badge } from '../../core/ui/Badge';
import { formatTime } from '../../core/ui/format';
import type { Column } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { Price } from '../../core/ui/Price';
import { type Trip, TRIP_STATUSES } from './trip';
import { TripDetails } from './TripDetails';

const DEPARTURE: Column<Trip> = {
  title: "Jo'nash vaqti",
  render: ({ trip }) => formatTime(trip.departAt),
};
const TERMS: Column<Trip>[] = [
  { title: 'Narx', render: ({ trip }) => <Price soums={trip.pricePerPerson} /> },
  { title: "O'rinlar", render: ({ trip }) => trip.seats },
  { title: 'Holati', render: ({ trip }) => <Badge {...TRIP_STATUSES[trip.status]} /> },
];

export const TRIP_COLUMNS: Column<Trip>[] = [
  { title: 'Haydovchi', render: ({ driver }) => <PersonLabel person={driver} /> },
  DEPARTURE,
  ...TERMS,
];

/** Haydovchining o'z sahifasida uning ismi takrorlanmaydi. */
export const OWN_TRIP_COLUMNS: Column<Trip>[] = [DEPARTURE, ...TERMS];

export const tripTable = {
  path: '/api/v1/admin/trips',
  emptyText: "Bunday safar yo'q.",
  idOf: ({ trip }: Trip) => trip.id,
  details: {
    titleOf: ({ trip }: Trip) => `Safar, ${formatTime(trip.departAt)}`,
    render: (trip: Trip) => <TripDetails trip={trip} />,
  },
};
