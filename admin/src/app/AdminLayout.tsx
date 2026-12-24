import { useQuery } from '@tanstack/react-query';
import { Navigate, Outlet } from 'react-router';
import { getJson, signOut } from '../core/api/client';
import { useSession } from '../core/api/session';
import { Brand } from '../core/ui/Brand';
import { Icon } from '../core/ui/Icon';
import { SectionMenu } from './SectionMenu';
import { UserSearch } from './UserSearch';

interface Profile {
  firstName: string;
  lastName: string | null;
  role: 'USER' | 'ADMIN';
}

/** Rol faqat ko'rinish uchun tekshiriladi, ma'lumotni server himoya qiladi. */
export function AdminLayout() {
  const session = useSession();
  const profile = useQuery({
    queryKey: ['me'],
    queryFn: () => getJson<Profile>('/api/v1/me'),
    enabled: session !== null,
  });
  const leave = () => {
    // Bu oynada sessiya darrov yopiladi; server javob bermasa, token o'z muddatida eskiradi
    signOut().catch((error: unknown) => console.warn('Logout request failed', error));
  };

  if (!session) return <Navigate to="/login" replace />;
  if (profile.isPending) return <p className="state muted">Yuklanmoqda…</p>;
  if (profile.isError) {
    return (
      <main className="login">
        <p className="error" role="alert">
          {profile.error.message}
        </p>
        <button onClick={() => void profile.refetch()}>Qayta urinish</button>
        <button onClick={leave}>Chiqish</button>
      </main>
    );
  }
  const { firstName, lastName } = profile.data;
  const fullName = [firstName, lastName].filter(Boolean).join(' ');
  if (profile.data.role !== 'ADMIN') {
    return (
      <main className="login">
        <h1>Ruxsat yo'q</h1>
        <p>{fullName}, bu hisob administrator emas.</p>
        <button onClick={leave}>Boshqa hisob bilan kirish</button>
      </main>
    );
  }
  return (
    <div className="panel">
      <header>
        <Brand />
        <SectionMenu />
        <div className="account">
          <span>{fullName}</span>
          <button onClick={leave}>
            <Icon name="leave" />
            Chiqish
          </button>
        </div>
      </header>
      <main className="content">
        <UserSearch />
        <Outlet />
      </main>
    </div>
  );
}
