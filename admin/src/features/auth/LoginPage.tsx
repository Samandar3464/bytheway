import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Navigate } from 'react-router';
import { fetchTelegramClientId, signIn } from '../../core/api/client';
import { useSession } from '../../core/api/session';
import { ActionError } from '../../core/ui/ActionError';
import { askTelegram } from './telegram';

export function LoginPage() {
  const session = useSession();
  const queries = useQueryClient();
  const client = useQuery({ queryKey: ['telegram-client'], queryFn: fetchTelegramClientId });
  const login = useMutation({
    mutationFn: async (clientId: number) => {
      const idToken = await askTelegram(clientId);
      if (!idToken) return;
      // Oldingi hisobning ma'lumoti yangi hisobga ko'rinmasin
      queries.clear();
      await signIn(idToken);
    },
  });

  if (session) return <Navigate to="/" replace />;
  return (
    <main className="login">
      <h1>ByTheWay admin</h1>
      <p>Administrator sifatida ro'yxatga olingan telefon bilan kiring.</p>
      <button
        className="primary"
        disabled={!client.data || login.isPending}
        onClick={() => client.data && login.mutate(client.data)}
      >
        Telegram orqali kirish
      </button>
      <ActionError error={client.error ?? login.error} />
      {client.isError && <button onClick={() => void client.refetch()}>Qayta urinish</button>}
    </main>
  );
}
