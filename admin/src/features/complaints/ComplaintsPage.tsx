import { PagedList } from '../../core/ui/PagedList';
import { StatusFilter } from '../../core/ui/StatusFilter';
import { useListParams } from '../../core/ui/useListParams';
import { ComplaintCard } from './ComplaintCard';
import type { Complaint, ComplaintStatus } from './complaint';

const STATUSES: Record<ComplaintStatus, string> = { OPEN: 'Ochiq', RESOLVED: 'Yopilgan' };

export function ComplaintsPage() {
  const { filter, page, setFilter, setPage } = useListParams('status', 'OPEN');
  return (
    <>
      <h1>Shikoyatlar</h1>
      <StatusFilter options={STATUSES} value={filter} onChange={setFilter} />
      <PagedList<Complaint>
        path="/api/v1/admin/complaints"
        params={{ status: filter }}
        page={page}
        onPageChange={setPage}
        emptyText="Bunday shikoyat yo'q."
        renderItem={(complaint) => <ComplaintCard key={complaint.id} complaint={complaint} />}
      />
    </>
  );
}
