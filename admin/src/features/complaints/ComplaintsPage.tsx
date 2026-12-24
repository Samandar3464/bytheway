import { Badge } from '../../core/ui/Badge';
import { formatTime } from '../../core/ui/format';
import { type Column, PagedTable } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { StatusFilter } from '../../core/ui/StatusFilter';
import { useListParams } from '../../core/ui/useListParams';
import { type Complaint, REASONS, STATUSES } from './complaint';
import { ComplaintDetails } from './ComplaintDetails';

const COLUMNS: Column<Complaint>[] = [
  { title: 'Sababi', render: ({ reason }) => <strong>{REASONS[reason]}</strong> },
  { title: 'Kim ustidan', render: ({ accused }) => <PersonLabel person={accused} /> },
  { title: 'Kim yozgan', render: ({ author }) => <PersonLabel person={author} /> },
  { title: 'Vaqti', render: ({ createdAt }) => formatTime(createdAt) },
  { title: 'Holati', render: ({ status }) => <Badge {...STATUSES[status]} /> },
];

export function ComplaintsPage() {
  const { filter, page, setFilter, setPage } = useListParams('status', 'OPEN');
  return (
    <>
      <h1>Shikoyatlar</h1>
      <StatusFilter options={STATUSES} value={filter} onChange={setFilter} />
      <PagedTable<Complaint>
        path="/api/v1/admin/complaints"
        params={{ status: filter }}
        page={page}
        onPageChange={setPage}
        emptyText="Bunday shikoyat yo'q."
        columns={COLUMNS}
        idOf={({ id }) => id}
        titleOf={({ reason }) => REASONS[reason]}
        renderDetails={(complaint) => <ComplaintDetails complaint={complaint} />}
      />
    </>
  );
}
