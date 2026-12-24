import { Badge } from '../../core/ui/Badge';
import { formatTime } from '../../core/ui/format';
import type { Column } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { Price } from '../../core/ui/Price';
import { REQUEST_STATUSES, type RideRequest } from './rideRequest';
import { RideRequestDetails } from './RideRequestDetails';

/** Yo'lovchining o'z sahifasida uning ismi takrorlanmaydi. */
export const OWN_REQUEST_COLUMNS: Column<RideRequest>[] = [
  { title: "Jo'nash vaqti", render: ({ request }) => formatTime(request.departAt) },
  { title: 'Narx', render: ({ request }) => <Price soums={request.pricePerPerson} /> },
  { title: 'Kishi', render: ({ request }) => request.partySize },
  { title: 'Holati', render: ({ request }) => <Badge {...REQUEST_STATUSES[request.status]} /> },
];

export const REQUEST_COLUMNS: Column<RideRequest>[] = [
  { title: "Yo'lovchi", render: ({ passenger }) => <PersonLabel person={passenger} /> },
  ...OWN_REQUEST_COLUMNS,
];

export const rideRequestTable = {
  path: '/api/v1/admin/ride-requests',
  emptyText: "Bunday e'lon yo'q.",
  idOf: ({ request }: RideRequest) => request.id,
  details: {
    titleOf: ({ request }: RideRequest) => `Yo'lovchi e'loni, ${formatTime(request.departAt)}`,
    render: (request: RideRequest) => <RideRequestDetails rideRequest={request} />,
  },
};
