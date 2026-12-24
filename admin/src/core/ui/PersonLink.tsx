import { Link } from 'react-router';
import type { Person } from '../api/page';
import { PersonLabel } from './PersonLabel';

export function PersonLink({ person }: { person: Person }) {
  return (
    <Link to={`/users/${person.id}`}>
      <PersonLabel person={person} />
    </Link>
  );
}
