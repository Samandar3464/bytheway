import type { Person } from '../../core/api/page';
import type { Status } from '../../core/ui/Badge';

export interface User extends Person {
  birthDate: string | null;
  photoId: string | null;
  language: 'UZ' | 'RU';
  role: 'USER' | 'ADMIN';
  status: 'ACTIVE' | 'BLOCKED';
  blockReason: string | null;
  blockedAt: string | null;
  createdAt: string;
}

export function standingOf(user: User): Status {
  if (user.status === 'BLOCKED') return { text: 'Bloklangan', tone: 'danger' };
  if (user.role === 'ADMIN') return { text: 'Administrator', tone: 'waiting' };
  return { text: 'Faol', tone: 'success' };
}
