import type { Person } from '../../core/api/page';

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
