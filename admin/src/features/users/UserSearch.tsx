import type { SubmitEvent } from 'react';
import { Icon } from '../../core/ui/Icon';

interface UserSearchProps {
  query: string;
  onSearch: (query: string) => void;
}

export function UserSearch({ query, onSearch }: UserSearchProps) {
  const submit = (event: SubmitEvent<HTMLFormElement>) => {
    event.preventDefault();
    onSearch((new FormData(event.currentTarget).get('query') as string).trim());
  };
  return (
    <form className="search" role="search" onSubmit={submit}>
      <Icon name="search" />
      <input
        key={query}
        type="search"
        name="query"
        maxLength={100}
        defaultValue={query}
        placeholder="Ism yoki telefon"
        aria-label="Ism yoki telefon"
      />
    </form>
  );
}
