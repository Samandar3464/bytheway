import type { Person } from '../../core/api/page';

export interface Rating {
  bookingId: string;
  author: Person;
  rated: Person;
  score: number;
  comment: string | null;
  createdAt: string;
}
