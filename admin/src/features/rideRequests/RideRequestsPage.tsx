import { PagedTable } from '../../core/ui/PagedTable';
import { StatusFilter } from '../../core/ui/StatusFilter';
import { useListParams } from '../../core/ui/useListParams';
import { REQUEST_STATUSES, type RideRequest } from './rideRequest';
import { REQUEST_COLUMNS, rideRequestTable } from './rideRequestTable';

export function RideRequestsPage() {
  const { filter, page, setFilter, setPage } = useListParams('status');
  return (
    <>
      <h1>Yo'lovchi e'lonlari</h1>
      <StatusFilter
        options={REQUEST_STATUSES}
        allText="Hammasi"
        value={filter}
        onChange={setFilter}
      />
      <PagedTable<RideRequest>
        {...rideRequestTable}
        columns={REQUEST_COLUMNS}
        params={{ status: filter }}
        page={page}
        onPageChange={setPage}
      />
    </>
  );
}
