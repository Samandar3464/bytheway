import { ActionError } from '../../core/ui/ActionError';
import { Badge } from '../../core/ui/Badge';
import { Facts } from '../../core/ui/Facts';
import { formatPhone, formatTime } from '../../core/ui/format';
import { useAdminAction } from '../../core/ui/useAdminAction';
import { BlockButton } from './BlockButton';
import { standingOf, type User } from './user';

export function UserDetails({ user }: { user: User }) {
  const action = useAdminAction();
  const isBlocked = user.status === 'BLOCKED';

  return (
    <>
      <Facts
        items={{
          Holati: <Badge {...standingOf(user)} />,
          Telefon: <span className="mono">{formatPhone(user.phone)}</span>,
          "Ro'yxatdan o'tgan": formatTime(user.createdAt),
          Bloklangan: user.blockedAt && formatTime(user.blockedAt),
          'Bloklash sababi': user.blockReason,
        }}
      />
      <div className="actions end">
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
    </>
  );
}
