import { type SyntheticEvent, useState } from 'react';
import type { StartedLogin } from '../../core/api/client';
import { ActionError } from '../../core/ui/ActionError';

interface Props {
  started: StartedLogin;
  pending: boolean;
  error: Error | null;
  onSubmit: (code: string) => void;
  onChangePhone: () => void;
}

export function CodeForm({ started, pending, error, onSubmit, onChangePhone }: Props) {
  const [code, setCode] = useState('');

  function submit(event: SyntheticEvent) {
    event.preventDefault();
    onSubmit(code);
  }

  return (
    <form onSubmit={submit}>
      <p>
        {started.codeSent
          ? 'Telegram botimiz sizga 6 xonali kod yubordi.'
          : 'Telegram botimizni oching, Start va "Raqamni yuborish" tugmalarini bosing. Bot yuborgan 6 xonali kodni shu yerga yozing.'}
      </p>
      <a href={started.botUrl} target="_blank" rel="noreferrer">
        {started.codeSent ? 'Kod kelmadi, botni ochish' : 'Telegram botni ochish'}
      </a>
      <label>
        Kod
        <input
          inputMode="numeric"
          autoComplete="one-time-code"
          pattern="[0-9]{6}"
          title="6 ta raqam"
          maxLength={6}
          required
          autoFocus
          value={code}
          onChange={(event) => setCode(event.target.value)}
        />
      </label>
      <button className="primary" disabled={pending}>
        Kirish
      </button>
      <button type="button" onClick={onChangePhone}>
        Raqamni o'zgartirish
      </button>
      <ActionError error={error} />
    </form>
  );
}
