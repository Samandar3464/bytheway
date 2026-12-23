import { type SyntheticEvent, useState } from 'react';
import { ActionError } from '../../core/ui/ActionError';
import { toFullPhone } from './phone';

interface Props {
  pending: boolean;
  error: Error | null;
  onSubmit: (phone: string) => void;
}

export function PhoneForm({ pending, error, onSubmit }: Props) {
  const [phone, setPhone] = useState('');

  function submit(event: SyntheticEvent) {
    event.preventDefault();
    onSubmit(toFullPhone(phone));
  }

  return (
    <form onSubmit={submit}>
      <p>Administrator sifatida ro'yxatga olingan telefon bilan kiring.</p>
      <label>
        Telefon raqami
        <input
          type="tel"
          autoComplete="tel"
          placeholder="90 123 45 67"
          required
          autoFocus
          value={phone}
          onChange={(event) => setPhone(event.target.value)}
        />
      </label>
      <button className="primary" disabled={pending}>
        Kod olish
      </button>
      <ActionError error={error} />
    </form>
  );
}
