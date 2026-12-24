import type { Person } from '../../core/api/page';
import type { GeoPoint } from '../../core/map/PlaceName';
import type { Status } from '../../core/ui/Badge';

export type RideRequestStatus = 'OPEN' | 'MATCHED' | 'EXPIRED' | 'CANCELLED';

export interface RideRequest {
  request: {
    id: string;
    status: RideRequestStatus;
    pickup: GeoPoint;
    dropoff: GeoPoint;
    departAt: string;
    partySize: number;
    pricePerPerson: number;
  };
  passenger: Person;
  createdAt: string;
}

export const REQUEST_STATUSES: Record<RideRequestStatus, Status> = {
  OPEN: { text: 'Faol', tone: 'waiting' },
  MATCHED: { text: 'Kelishilgan', tone: 'success' },
  EXPIRED: { text: 'Muddati tugagan', tone: 'neutral' },
  CANCELLED: { text: 'Bekor qilingan', tone: 'danger' },
};
