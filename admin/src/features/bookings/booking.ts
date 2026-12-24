import type { Person } from '../../core/api/page';
import type { GeoPoint } from '../../core/map/PlaceName';
import type { Status } from '../../core/ui/Badge';

export type BookingStatus = 'ACCEPTED' | 'PICKED_UP' | 'COMPLETED' | 'CANCELLED' | 'NO_SHOW';

export interface Booking {
  id: string;
  status: BookingStatus;
  tripId: string;
  rideRequestId: string;
  driver: Person;
  passenger: Person;
  pricePerPerson: number;
  partySize: number;
  pickup: GeoPoint;
  dropoff: GeoPoint;
  pickupAt: string;
  createdAt: string;
}

export const BOOKING_STATUSES: Record<BookingStatus, Status> = {
  ACCEPTED: { text: 'Kelishilgan', tone: 'waiting' },
  PICKED_UP: { text: "Yo'lda", tone: 'success' },
  COMPLETED: { text: 'Yakunlangan', tone: 'neutral' },
  CANCELLED: { text: 'Bekor qilingan', tone: 'danger' },
  NO_SHOW: { text: "Yo'lovchi kelmadi", tone: 'danger' },
};
