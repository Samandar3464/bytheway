import { useQuery } from '@tanstack/react-query';
import { Navigate, NavLink, Outlet } from 'react-router';
import { getJson, signOut } from '../core/api/client';
import { useSession } from '../core/api/session';

interface Profile {
  name: string;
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
  if (profile.data.role !== 'ADMIN') {
    return (
      <main className="login">
        <h1>Ruxsat yo'q</h1>
        <p>{profile.data.name}, bu hisob administrator emas.</p>
        <button onClick={leave}>Boshqa hisob bilan kirish</button>
      </main>
    );
  }
  return (
    <div className="panel">
      <header>
        <strong>ByTheWay admin</strong>
        <nav aria-label="Bo'limlar">
          <NavLink to="/drivers">Haydovchi arizalari</NavLink>
          <NavLink to="/complaints">Shikoyatlar</NavLink>
          <NavLink to="/users">Foydalanuvchilar</NavLink>
        </nav>
        <div className="account">
          <span className="muted">{profile.data.name}</span>
          <button onClick={leave}>Chiqish</button>
        </div>
      </header>
      <main className="content">
        <Outlet />
      </main>
    </div>
  );
}
