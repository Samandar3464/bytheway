import type { Person } from '../../core/api/page';

export type ComplaintStatus = 'OPEN' | 'RESOLVED';
export type ComplaintReason =
  'NO_SHOW' | 'UNSAFE_DRIVING' | 'RUDE_BEHAVIOR' | 'PRICE_CHANGED' | 'OTHER';

export interface Complaint {
  id: string;
  reason: ComplaintReason;
  comment: string | null;
  status: ComplaintStatus;
  createdAt: string;
  resolution: string | null;
  author: Person;
  accused: Person;
}
