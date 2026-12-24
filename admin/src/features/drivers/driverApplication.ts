import type { Person } from '../../core/api/page';
import type { Status } from '../../core/ui/Badge';

export type VerificationStatus = 'PENDING' | 'APPROVED' | 'REJECTED';

export interface DriverApplication {
  verification: {
    id: string;
    status: VerificationStatus;
    vehicle: { model: string; plate: string; color: string; seats: number };
    submittedAt: string;
    rejectionReason: string | null;
  };
  driver: Person;
}

export const STATUSES: Record<VerificationStatus, Status> = {
  PENDING: { text: 'Kutilmoqda', tone: 'waiting' },
  APPROVED: { text: 'Tasdiqlangan', tone: 'success' },
  REJECTED: { text: 'Rad etilgan', tone: 'danger' },
};
