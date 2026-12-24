import type { Person } from '../../core/api/page';
import type { Status } from '../../core/ui/Badge';

export type ComplaintStatus = 'OPEN' | 'RESOLVED';
export type ComplaintReason =
  'NO_SHOW' | 'UNSAFE_DRIVING' | 'RUDE_BEHAVIOR' | 'PRICE_CHANGED' | 'OTHER';

export interface Complaint {
  id: string;
  bookingId: string;
  reason: ComplaintReason;
  comment: string | null;
  status: ComplaintStatus;
  createdAt: string;
  resolution: string | null;
  author: Person;
  accused: Person;
}

export const STATUSES: Record<ComplaintStatus, Status> = {
  OPEN: { text: 'Ochiq', tone: 'waiting' },
  RESOLVED: { text: 'Yopilgan', tone: 'neutral' },
};

export const REASONS: Record<ComplaintReason, string> = {
  NO_SHOW: 'Kelmadi',
  UNSAFE_DRIVING: 'Xavfli haydadi',
  RUDE_BEHAVIOR: "Qo'pol muomala",
  PRICE_CHANGED: "Kelishilgan narxni o'zgartirdi",
  OTHER: 'Boshqa sabab',
};
