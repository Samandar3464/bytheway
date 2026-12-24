import { useSearchParams } from 'react-router';
import { Badge } from '../../core/ui/Badge';
import { formatTime } from '../../core/ui/format';
import { type Column, PagedTable } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { StatusFilter } from '../../core/ui/StatusFilter';
import { useListParams } from '../../core/ui/useListParams';
import { standingOf, type User, USER_STATUSES } from './user';

const COLUMNS: Column<User>[] = [
  { title: 'Foydalanuvchi', render: (user) => <PersonLabel person={user} /> },
  { title: "Ro'yxatdan o'tgan", render: ({ createdAt }) => formatTime(createdAt) },
  { title: 'Holati', render: (user) => <Badge {...standingOf(user)} /> },
];

/** Qidiruv maydoni panelning tepasida, u hamma bo'limda ko'rinadi. */
export function UsersPage() {
  const { filter, page, setFilter, setPage } = useListParams('status');
  const query = useSearchParams()[0].get('query') ?? '';
  return (
    <>
      <h1>Foydalanuvchilar</h1>
      {query && <p className="muted">Qidiruv: {query}</p>}
      <StatusFilter options={USER_STATUSES} allText="Hammasi" value={filter} onChange={setFilter} />
      <PagedTable<User>
        path="/api/v1/admin/users"
        params={{ query, status: filter }}
        page={page}
        onPageChange={setPage}
        emptyText="Foydalanuvchi topilmadi."
        columns={COLUMNS}
        idOf={({ id }) => id}
        linkTo={({ id }) => `/users/${id}`}
      />
    </>
  );
}
