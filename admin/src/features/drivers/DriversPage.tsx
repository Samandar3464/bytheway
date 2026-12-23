import { PagedList } from '../../core/ui/PagedList';
import { StatusFilter } from '../../core/ui/StatusFilter';
import { useListParams } from '../../core/ui/useListParams';
import { ApplicationCard } from './ApplicationCard';
import type { DriverApplication, VerificationStatus } from './driverApplication';

const STATUSES: Record<VerificationStatus, string> = {
  PENDING: 'Kutilmoqda',
  APPROVED: 'Tasdiqlangan',
  REJECTED: 'Rad etilgan',
};

export function DriversPage() {
  const { filter, page, setFilter, setPage } = useListParams('status', 'PENDING');
  return (
    <>
      <h1>Haydovchi arizalari</h1>
      <StatusFilter options={STATUSES} value={filter} onChange={setFilter} />
      <PagedList<DriverApplication>
        path="/api/v1/admin/driver-verifications"
        params={{ status: filter }}
        page={page}
        onPageChange={setPage}
        emptyText="Bunday ariza yo'q."
        renderItem={(application) => (
          <ApplicationCard key={application.verification.id} application={application} />
        )}
      />
    </>
  );
}
