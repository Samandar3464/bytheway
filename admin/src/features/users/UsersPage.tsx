import { Badge } from '../../core/ui/Badge';
import { formatTime } from '../../core/ui/format';
import { type Column, PagedTable } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { useListParams } from '../../core/ui/useListParams';
import { standingOf, type User } from './user';
import { UserDetails } from './UserDetails';

const COLUMNS: Column<User>[] = [
  { title: 'Foydalanuvchi', render: (user) => <PersonLabel person={user} /> },
  { title: "Ro'yxatdan o'tgan", render: ({ createdAt }) => formatTime(createdAt) },
  { title: 'Holati', render: (user) => <Badge {...standingOf(user)} /> },
];

/** Qidiruv maydoni panelning tepasida, u hamma bo'limda ko'rinadi. */
export function UsersPage() {
  const { filter, page, setPage } = useListParams('query');
  return (
    <>
      <h1>Foydalanuvchilar</h1>
      {filter && <p className="muted">Qidiruv: {filter}</p>}
      <PagedTable<User>
        path="/api/v1/admin/users"
        params={{ query: filter }}
        page={page}
        onPageChange={setPage}
        emptyText="Foydalanuvchi topilmadi."
        columns={COLUMNS}
        idOf={({ id }) => id}
        titleOf={({ name }) => name}
        renderDetails={(user) => <UserDetails user={user} />}
      />
    </>
  );
}
