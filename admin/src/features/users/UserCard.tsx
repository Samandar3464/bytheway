import { useQuery } from '@tanstack/react-query';
import { getBlob, getJson } from '../../core/api/client';
import { useIsChief } from '../../core/api/useProfile';
import { ActionError } from '../../core/ui/ActionError';
import { Badge } from '../../core/ui/Badge';
import { BlobImage } from '../../core/ui/BlobImage';
import { Facts } from '../../core/ui/Facts';
import { formatDate, formatPhone, formatTime } from '../../core/ui/format';
import { ReasonButton } from '../../core/ui/ReasonButton';
import { useAdminAction } from '../../core/ui/useAdminAction';
import { BlockButton } from './BlockButton';
import { standingOf, type User } from './user';

const LANGUAGES = { UZ: "O'zbekcha", RU: 'Ruscha' };

export function UserCard({ user }: { user: User }) {
  const action = useAdminAction();
  const isChief = useIsChief();
  const isBlocked = user.status === 'BLOCKED';

  return (
    <article className="card">
      <div className="title">
        {user.photoId && <Avatar photoId={user.photoId} name={user.name} />}
        <h1>{user.name}</h1>
        <Badge {...standingOf(user)} />
      </div>
      <Facts
        items={{
          Telefon: <span className="mono">{formatPhone(user.phone)}</span>,
          "Tug'ilgan sana": user.birthDate && formatDate(user.birthDate),
          Til: LANGUAGES[user.language],
          Reyting: <Rating userId={user.id} />,
          "Ro'yxatdan o'tgan": formatTime(user.createdAt),
          Bloklangan: user.blockedAt && formatTime(user.blockedAt),
          'Bloklash sababi': user.blockReason,
        }}
      />
      <div className="actions">
        {isBlocked && (
          <button
            disabled={action.isPending}
            onClick={() => action.mutate({ path: `/api/v1/admin/users/${user.id}/unblock` })}
          >
            Blokdan chiqarish
          </button>
        )}
        {user.photoId && (
          <ReasonButton
            text="Rasmni olib tashlash"
            title={`${user.name}: profil rasmini olib tashlash`}
            label="Sababi, jurnalda qoladi"
            disabled={action.isPending}
            onSubmit={(reason) =>
              action.mutate({
                path: `/api/v1/admin/users/${user.id}/remove-photo`,
                body: { reason },
              })
            }
          />
        )}
        {isChief && !isBlocked && user.role === 'USER' && (
          <ReasonButton
            text="Moderator qilish"
            title={`${user.name}: moderator qilish`}
            label="Sababi. U ariza, shikoyat va telefon raqamlarini ko'radi, odamlarni bloklay oladi"
            disabled={action.isPending}
            onSubmit={(reason) =>
              action.mutate({
                path: `/api/v1/admin/administrators/${user.id}/appoint`,
                body: { reason },
              })
            }
          />
        )}
        {isChief && user.role === 'MODERATOR' && (
          <ReasonButton
            text="Moderatorlikdan olish"
            title={`${user.name}: moderatorlikdan olish`}
            label="Sababi, jurnalda qoladi. Panel unga darrov yopiladi"
            className="danger"
            disabled={action.isPending}
            onSubmit={(reason) =>
              action.mutate({
                path: `/api/v1/admin/administrators/${user.id}/dismiss`,
                body: { reason },
              })
            }
          />
        )}
        {!isBlocked && user.role === 'USER' && <BlockButton user={user} action={action} />}
      </div>
      <ActionError error={action.error} />
    </article>
  );
}

function Avatar({ photoId, name }: { photoId: string; name: string }) {
  const path = `/api/v1/photos/${photoId}`;
  const { data } = useQuery({ queryKey: [path], queryFn: () => getBlob(path) });
  return data ? <BlobImage blob={data} alt={name} className="avatar" /> : null;
}

function Rating({ userId }: { userId: string }) {
  const path = `/api/v1/admin/users/${userId}/rating`;
  const { data, isError } = useQuery({
    queryKey: [path],
    queryFn: () => getJson<{ rating: { average: number; count: number } | null }>(path),
  });
  if (isError) return <span className="error">Olib bo'lmadi</span>;
  if (!data) return <span className="muted">Yuklanmoqda…</span>;
  if (!data.rating) return <span className="muted">Hali baholanmagan</span>;
  return (
    <>
      <span className="star">★</span> {data.rating.average} ({data.rating.count})
    </>
  );
}
