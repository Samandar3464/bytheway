import { ActionError } from '../../core/ui/ActionError';
import { Badge } from '../../core/ui/Badge';
import { Facts } from '../../core/ui/Facts';
import { formatTime } from '../../core/ui/format';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { ReasonButton } from '../../core/ui/ReasonButton';
import { useAdminAction } from '../../core/ui/useAdminAction';
import { BlockButton } from '../users/BlockButton';
import { type Complaint, STATUSES } from './complaint';

export function ComplaintDetails({ complaint }: { complaint: Complaint }) {
  const { accused } = complaint;
  const block = useAdminAction();
  const resolve = useAdminAction();

  return (
    <>
      <Facts
        items={{
          Holati: <Badge {...STATUSES[complaint.status]} />,
          Izoh: complaint.comment,
          'Kim ustidan': <PersonLabel person={accused} />,
          'Kim yozgan': <PersonLabel person={complaint.author} />,
          Vaqti: formatTime(complaint.createdAt),
          Qaror: complaint.resolution,
        }}
      />
      {complaint.status === 'OPEN' && (
        <div className="actions end">
          <BlockButton user={accused} action={block} />
          <ReasonButton
            text="Yopish"
            title="Shikoyatni yopish"
            label="Qanday qaror qilindi?"
            className="primary"
            disabled={resolve.isPending}
            onSubmit={(resolution) =>
              resolve.mutate({
                path: `/api/v1/admin/complaints/${complaint.id}/resolve`,
                body: { resolution },
              })
            }
          />
        </div>
      )}
      {block.isSuccess && <p role="status">{accused.name} bloklandi.</p>}
      <ActionError error={block.error ?? resolve.error} />
    </>
  );
}
