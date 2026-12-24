import type { Status } from '../../core/ui/Badge';
import { PagedTable } from '../../core/ui/PagedTable';
import { StatusFilter } from '../../core/ui/StatusFilter';
import { useListParams } from '../../core/ui/useListParams';
import type { Rating } from './rating';
import { RATING_COLUMNS, ratingTable } from './ratingTable';

const LOW = '2';

/** Kalit: ko'rsatiladigan eng yuqori ball. */
const LIMITS: Record<string, Status> = {
  [LOW]: { text: 'Past, 1 va 2 ball', tone: 'danger' },
  5: { text: 'Hammasi', tone: 'neutral' },
};

export function RatingsPage() {
  const { filter, page, setFilter, setPage } = useListParams('maxScore', LOW);
  return (
    <>
      <h1>Baholar</h1>
      <StatusFilter options={LIMITS} value={filter} onChange={setFilter} />
      <PagedTable<Rating>
        {...ratingTable}
        path="/api/v1/admin/ratings"
        params={{ maxScore: filter }}
        page={page}
        onPageChange={setPage}
        emptyText="Bunday baho yo'q."
        columns={RATING_COLUMNS}
      />
    </>
  );
}
