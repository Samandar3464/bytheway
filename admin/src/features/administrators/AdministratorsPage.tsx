import { Badge } from '../../core/ui/Badge';
import { type Column, PagedTable } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { useListParams } from '../../core/ui/useListParams';
import { standingOf, type User } from '../users/user';

const COLUMNS: Column<User>[] = [
  { title: 'Odam', render: (user) => <PersonLabel person={user} /> },
  { title: 'Darajasi', render: (user) => <Badge {...standingOf(user)} /> },
];

export function AdministratorsPage() {
  const { page, setPage } = useListParams('');
  return (
    <>
      <h1>Administratorlar</h1>
      <p className="muted">
        Moderator sozlamalar va administratorlardan boshqa hamma bo'limda ishlaydi. Uni tayinlash
        uchun odamni Foydalanuvchilar bo'limidan topib, sahifasini oching. Bosh administratorlar
        ro'yxati serverdagi ADMIN_PHONES sozlamasida turadi.
      </p>
      <PagedTable<User>
        path="/api/v1/admin/administrators"
        params={{}}
        page={page}
        onPageChange={setPage}
        emptyText="Administrator yo'q."
        columns={COLUMNS}
        idOf={({ id }) => id}
        linkTo={({ id }) => `/users/${id}`}
      />
    </>
  );
}
