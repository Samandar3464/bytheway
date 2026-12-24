import { PagedTable } from '../../core/ui/PagedTable';
import { StatusFilter } from '../../core/ui/StatusFilter';
import { useListParams } from '../../core/ui/useListParams';
import { type Booking, BOOKING_STATUSES } from './booking';
import { bookingTable } from './bookingTable';

export function BookingsPage() {
  const { filter, page, setFilter, setPage } = useListParams('status');
  return (
    <>
      <h1>Kelishuvlar</h1>
      <StatusFilter
        options={BOOKING_STATUSES}
        allText="Hammasi"
        value={filter}
        onChange={setFilter}
      />
      <PagedTable<Booking>
        {...bookingTable}
        params={{ status: filter }}
        page={page}
        onPageChange={setPage}
      />
    </>
  );
}
