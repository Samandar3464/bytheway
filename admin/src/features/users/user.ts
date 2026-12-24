import type { Person } from '../../core/api/page';
import type { Role } from '../../core/api/useProfile';
import type { Status } from '../../core/ui/Badge';

export interface User extends Person {
  birthDate: string | null;
  photoId: string | null;
  language: 'UZ' | 'RU';
  role: Role;
  status: 'ACTIVE' | 'BLOCKED';
  blockReason: string | null;
  blockedAt: string | null;
  createdAt: string;
}

export const USER_STATUSES: Record<User['status'], Status> = {
  ACTIVE: { text: 'Faol', tone: 'success' },
  BLOCKED: { text: 'Bloklangan', tone: 'danger' },
};

export function standingOf(user: User): Status {
  if (user.status === 'BLOCKED') return USER_STATUSES.BLOCKED;
  if (user.role === 'ADMIN') return { text: 'Bosh administrator', tone: 'waiting' };
  if (user.role === 'MODERATOR') return { text: 'Moderator', tone: 'waiting' };
  return USER_STATUSES.ACTIVE;
}
