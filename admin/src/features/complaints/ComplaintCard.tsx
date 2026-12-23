import { ActionError } from '../../core/ui/ActionError';
import { describePerson, formatTime } from '../../core/ui/format';
import { ReasonButton } from '../../core/ui/ReasonButton';
import { useAdminAction } from '../../core/ui/useAdminAction';
import { BlockButton } from '../users/BlockButton';
import type { Complaint, ComplaintReason } from './complaint';

const REASONS: Record<ComplaintReason, string> = {
  NO_SHOW: 'Kelmadi',
  UNSAFE_DRIVING: 'Xavfli haydadi',
  RUDE_BEHAVIOR: "Qo'pol muomala",
  PRICE_CHANGED: "Kelishilgan narxni o'zgartirdi",
  OTHER: 'Boshqa sabab',
};

export function ComplaintCard({ complaint }: { complaint: Complaint }) {
  const { accused } = complaint;
  const block = useAdminAction();
  const resolve = useAdminAction();

  return (
    <article className="card">
      <h2>{REASONS[complaint.reason]}</h2>
      {complaint.comment && <p>{complaint.comment}</p>}
      <p>Kim ustidan: {describePerson(accused)}</p>
      <p>Kim yozgan: {describePerson(complaint.author)}</p>
      <p className="muted">Vaqti: {formatTime(complaint.createdAt)}</p>
      {complaint.resolution && <p>Qaror: {complaint.resolution}</p>}
      {complaint.status === 'OPEN' && (
        <div className="actions">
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
    </article>
  );
}
