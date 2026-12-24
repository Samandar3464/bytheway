import { Badge } from '../../core/ui/Badge';
import { formatTime } from '../../core/ui/format';
import { type Column, PagedTable } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { StatusFilter } from '../../core/ui/StatusFilter';
import { useListParams } from '../../core/ui/useListParams';
import { ApplicationDetails } from './ApplicationDetails';
import { type DriverApplication, STATUSES } from './driverApplication';

const COLUMNS: Column<DriverApplication>[] = [
  { title: 'Haydovchi', render: ({ driver }) => <PersonLabel person={driver} /> },
  {
    title: 'Mashina',
    render: ({ verification: { vehicle } }) => `${vehicle.model}, ${vehicle.color}`,
  },
  {
    title: 'Davlat raqami',
    render: ({ verification }) => <span className="mono">{verification.vehicle.plate}</span>,
  },
  { title: 'Yuborilgan', render: ({ verification }) => formatTime(verification.submittedAt) },
  { title: 'Holati', render: ({ verification }) => <Badge {...STATUSES[verification.status]} /> },
];

export function DriversPage() {
  const { filter, page, setFilter, setPage } = useListParams('status', 'PENDING');
  return (
    <>
      <h1>Haydovchi arizalari</h1>
      <StatusFilter options={STATUSES} value={filter} onChange={setFilter} />
      <PagedTable<DriverApplication>
        path="/api/v1/admin/driver-verifications"
        params={{ status: filter }}
        page={page}
        onPageChange={setPage}
        emptyText="Bunday ariza yo'q."
        columns={COLUMNS}
        idOf={({ verification }) => verification.id}
        details={{
          titleOf: ({ driver }) => driver.name,
          render: (application) => <ApplicationDetails application={application} />,
        }}
      />
    </>
  );
}
