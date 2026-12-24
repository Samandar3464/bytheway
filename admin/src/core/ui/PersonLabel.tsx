import type { Person } from '../api/page';
import { formatPhone } from './format';

export function PersonLabel({ person }: { person: Person }) {
  return (
    <span className="person">
      <strong>{person.name}</strong>
      <span className="mono muted">{formatPhone(person.phone)}</span>
    </span>
  );
}
