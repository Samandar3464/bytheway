import type { SubmitEvent } from 'react';
import { useLocation, useNavigate } from 'react-router';
import { Icon } from '../core/ui/Icon';

export function UserSearch() {
  const { pathname, search } = useLocation();
  const navigate = useNavigate();
  const current = pathname === '/users' ? (new URLSearchParams(search).get('query') ?? '') : '';

  const submit = (event: SubmitEvent<HTMLFormElement>) => {
    event.preventDefault();
    const query = (new FormData(event.currentTarget).get('query') as string).trim();
    void navigate(query ? `/users?${new URLSearchParams({ query })}` : '/users');
  };
  return (
    <form className="search" role="search" onSubmit={submit}>
      <Icon name="search" />
      <input
        key={current}
        type="search"
        name="query"
        maxLength={100}
        defaultValue={current}
        placeholder="Foydalanuvchi: ism yoki telefon"
        aria-label="Ism yoki telefon"
      />
    </form>
  );
}
