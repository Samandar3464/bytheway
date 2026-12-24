import { PagedTable } from '../../core/ui/PagedTable';
import { StatusFilter } from '../../core/ui/StatusFilter';
import { useListParams } from '../../core/ui/useListParams';
import { type Trip, TRIP_STATUSES } from './trip';
import { TRIP_COLUMNS, tripTable } from './tripTable';

export function TripsPage() {
  const { filter, page, setFilter, setPage } = useListParams('status');
  return (
    <>
      <h1>Safarlar</h1>
      <StatusFilter options={TRIP_STATUSES} allText="Hammasi" value={filter} onChange={setFilter} />
      <PagedTable<Trip>
        {...tripTable}
        columns={TRIP_COLUMNS}
        params={{ status: filter }}
        page={page}
        onPageChange={setPage}
      />
    </>
  );
}
