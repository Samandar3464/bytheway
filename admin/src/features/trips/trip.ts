import type { Person } from '../../core/api/page';
import type { GeoPoint } from '../../core/map/PlaceName';
import type { Status } from '../../core/ui/Badge';

export type TripStatus = 'PLANNED' | 'ACTIVE' | 'COMPLETED' | 'CANCELLED';

export interface Trip {
  trip: {
    id: string;
    status: TripStatus;
    start: GeoPoint;
    end: GeoPoint;
    departAt: string;
    seats: number;
    radiusKm: number;
    pricePerPerson: number;
    distanceMeters: number;
  };
  driver: Person;
  vehicle: { model: string; color: string; plate: string };
  createdAt: string;
}

export const TRIP_STATUSES: Record<TripStatus, Status> = {
  PLANNED: { text: 'Rejalangan', tone: 'waiting' },
  ACTIVE: { text: "Yo'lda", tone: 'success' },
  COMPLETED: { text: 'Yakunlangan', tone: 'neutral' },
  CANCELLED: { text: 'Bekor qilingan', tone: 'danger' },
};
