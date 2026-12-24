import { useQuery } from '@tanstack/react-query';
import { useParams } from 'react-router';
import { getJson } from '../../core/api/client';
import { DriverCard } from './DriverCard';
import { UserActivity } from './UserActivity';
import { UserCard } from './UserCard';
import type { User } from './user';

export function UserPage() {
  const { id } = useParams();
  const path = `/api/v1/admin/users/${id}`;
  const user = useQuery({ queryKey: [path], queryFn: () => getJson<User>(path) });

  if (user.isPending) return <p className="state muted">Yuklanmoqda…</p>;
  if (user.isError) {
    return (
      <div className="state">
        <p className="error" role="alert">
          {user.error.message}
        </p>
        <button onClick={() => void user.refetch()}>Qayta urinish</button>
      </div>
    );
  }
  return (
    <>
      <div className="profile">
        <UserCard user={user.data} />
        <DriverCard userId={user.data.id} />
      </div>
      <UserActivity key={user.data.id} userId={user.data.id} />
    </>
  );
}
