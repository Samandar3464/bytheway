import { useMutation, useQueryClient } from '@tanstack/react-query';
import { Navigate } from 'react-router';
import { confirmLogin, startLogin } from '../../core/api/client';
import { ApiError } from '../../core/api/ApiError';
import { useSession } from '../../core/api/session';
import { Brand } from '../../core/ui/Brand';
import { CodeForm } from './CodeForm';
import { PhoneForm } from './PhoneForm';

export function LoginPage() {
  const session = useSession();
  const queries = useQueryClient();
  const start = useMutation({ mutationFn: startLogin });
  const confirm = useMutation({
    mutationFn: async (attempt: { id: string; code: string }) => {
      // Oldingi hisobning ma'lumoti yangi hisobga ko'rinmasin
      queries.clear();
      await confirmLogin(attempt.id, attempt.code);
    },
  });
  const isExpired = confirm.error instanceof ApiError && confirm.error.status === 409;

  function restart() {
    start.reset();
    confirm.reset();
  }

  if (session) return <Navigate to="/" replace />;
  return (
    <main className="login">
      <Brand />
      {start.data && !isExpired ? (
        <CodeForm
          started={start.data}
          pending={confirm.isPending}
          error={confirm.error}
          onSubmit={(code) => confirm.mutate({ id: start.data.id, code })}
          onChangePhone={restart}
        />
      ) : (
        <PhoneForm
          pending={start.isPending}
          error={start.error ?? confirm.error}
          onSubmit={(phone) => {
            confirm.reset();
            start.mutate(phone);
          }}
        />
      )}
    </main>
  );
}
