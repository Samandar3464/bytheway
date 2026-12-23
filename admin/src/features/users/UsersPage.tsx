import type { SubmitEvent } from 'react';
import { PagedList } from '../../core/ui/PagedList';
import { useListParams } from '../../core/ui/useListParams';
import { UserCard } from './UserCard';
import type { User } from './user';

export function UsersPage() {
  const { filter, page, setFilter, setPage } = useListParams('query');
  const search = (event: SubmitEvent<HTMLFormElement>) => {
    event.preventDefault();
    const query = new FormData(event.currentTarget).get('query') as string;
    setFilter(query.trim());
  };

  return (
    <>
      <h1>Foydalanuvchilar</h1>
      <form className="search" role="search" onSubmit={search}>
        <input
          key={filter}
          type="search"
          name="query"
          maxLength={100}
          defaultValue={filter}
          placeholder="Ism yoki telefon"
          aria-label="Ism yoki telefon"
        />
        <button>Qidirish</button>
      </form>
      <PagedList<User>
        path="/api/v1/admin/users"
        params={{ query: filter }}
        page={page}
        onPageChange={setPage}
        emptyText="Foydalanuvchi topilmadi."
        renderItem={(user) => <UserCard key={user.id} user={user} />}
      />
    </>
  );
}
