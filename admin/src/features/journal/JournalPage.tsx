import { PagedTable } from '../../core/ui/PagedTable';
import { useListParams } from '../../core/ui/useListParams';
import { ACTIONS, type AdminAction } from './adminAction';
import { JOURNAL_COLUMNS, journalTable } from './journalTable';

export function JournalPage() {
  const { filter, page, setFilter, setPage } = useListParams('action');
  return (
    <>
      <h1>Jurnal</h1>
      <p className="muted">
        Administrator va moderatorlar paneldagi amallari: kim, qachon, kimga nisbatan va nega.
      </p>
      <select aria-label="Amal" value={filter} onChange={(event) => setFilter(event.target.value)}>
        <option value="">Hamma amal</option>
        {Object.entries(ACTIONS).map(([kind, { text }]) => (
          <option key={kind} value={kind}>
            {text}
          </option>
        ))}
      </select>
      <PagedTable<AdminAction>
        {...journalTable}
        columns={JOURNAL_COLUMNS}
        params={{ action: filter }}
        page={page}
        onPageChange={setPage}
      />
    </>
  );
}
