import { ActionError } from '../../core/ui/ActionError';
import { describePerson, formatTime } from '../../core/ui/format';
import { useAdminAction } from '../../core/ui/useAdminAction';
import { BlockButton } from './BlockButton';
import type { User } from './user';

export function UserCard({ user }: { user: User }) {
  const action = useAdminAction();
  const isBlocked = user.status === 'BLOCKED';

  return (
    <article className="card">
      <h2>{describePerson(user)}</h2>
      {user.role === 'ADMIN' && <p>Administrator</p>}
      <p className="muted">Ro'yxatdan o'tgan: {formatTime(user.createdAt)}</p>
      {isBlocked && user.blockedAt && (
        <p>
          Bloklangan ({formatTime(user.blockedAt)}): {user.blockReason}
        </p>
      )}
      <div className="actions">
        {isBlocked && (
          <button
            disabled={action.isPending}
            onClick={() => action.mutate({ path: `/api/v1/admin/users/${user.id}/unblock` })}
          >
            Blokdan chiqarish
          </button>
        )}
        {!isBlocked && user.role !== 'ADMIN' && <BlockButton user={user} action={action} />}
      </div>
      <ActionError error={action.error} />
    </article>
  );
}
