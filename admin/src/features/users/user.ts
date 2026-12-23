import type { Person } from '../../core/api/page';

export interface User extends Person {
  role: 'USER' | 'ADMIN';
  status: 'ACTIVE' | 'BLOCKED';
  blockReason: string | null;
  blockedAt: string | null;
  createdAt: string;
}
