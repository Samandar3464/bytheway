import type { Person } from '../../core/api/page';
import { Badge, type Status } from '../../core/ui/Badge';
import { EmbeddedTable } from '../../core/ui/EmbeddedTable';
import { formatTime } from '../../core/ui/format';
import type { Column } from '../../core/ui/PagedTable';
import { Price } from '../../core/ui/Price';

type OfferStatus = 'PENDING' | 'ACCEPTED' | 'REJECTED' | 'COUNTERED' | 'EXPIRED' | 'CANCELLED';

interface Offer {
  id: string;
  status: OfferStatus;
  driver: Person;
  passenger: Person;
  proposedBy: 'DRIVER' | 'PASSENGER';
  pricePerPerson: number;
  createdAt: string;
}

const STATUSES: Record<OfferStatus, Status> = {
  PENDING: { text: 'Javob kutilmoqda', tone: 'waiting' },
  ACCEPTED: { text: 'Qabul qilingan', tone: 'success' },
  REJECTED: { text: 'Rad etilgan', tone: 'danger' },
  COUNTERED: { text: 'Yangi narx aytilgan', tone: 'neutral' },
  EXPIRED: { text: 'Muddati tugagan', tone: 'neutral' },
  CANCELLED: { text: 'Bekor qilingan', tone: 'neutral' },
};

const COLUMNS: Column<Offer>[] = [
  { title: 'Vaqti', render: ({ createdAt }) => formatTime(createdAt) },
  {
    title: 'Kim taklif qildi',
    render: ({ proposedBy, driver, passenger }) =>
      proposedBy === 'DRIVER' ? `${driver.name} (haydovchi)` : `${passenger.name} (yo'lovchi)`,
  },
  { title: 'Narx', render: ({ pricePerPerson }) => <Price soums={pricePerPerson} /> },
  { title: 'Holati', render: ({ status }) => <Badge {...STATUSES[status]} /> },
];

interface OfferHistoryProps {
  params: { tripId?: string; rideRequestId?: string };
}

/** Eng yangi taklif birinchi. */
export function OfferHistory({ params }: OfferHistoryProps) {
  return (
    <EmbeddedTable<Offer>
      path="/api/v1/admin/offers"
      params={params}
      emptyText="Taklif bo'lmagan."
      columns={COLUMNS}
      idOf={({ id }) => id}
    />
  );
}
