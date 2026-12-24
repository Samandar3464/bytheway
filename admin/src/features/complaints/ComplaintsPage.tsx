import { PagedTable } from '../../core/ui/PagedTable';
import { StatusFilter } from '../../core/ui/StatusFilter';
import { useListParams } from '../../core/ui/useListParams';
import { type Complaint, STATUSES } from './complaint';
import { complaintTable } from './complaintTable';

export function ComplaintsPage() {
  const { filter, page, setFilter, setPage } = useListParams('status', 'OPEN');
  return (
    <>
      <h1>Shikoyatlar</h1>
      <StatusFilter options={STATUSES} value={filter} onChange={setFilter} />
      <PagedTable<Complaint>
        {...complaintTable}
        path="/api/v1/admin/complaints"
        params={{ status: filter }}
        page={page}
        onPageChange={setPage}
      />
    </>
  );
}
