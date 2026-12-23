import type { Person } from '../../core/api/page';
import { ReasonButton } from '../../core/ui/ReasonButton';
import type { useAdminAction } from '../../core/ui/useAdminAction';

interface BlockButtonProps {
  user: Person;
  action: ReturnType<typeof useAdminAction>;
}

export function BlockButton({ user, action }: BlockButtonProps) {
  return (
    <ReasonButton
      text="Bloklash"
      title={`${user.name}: bloklash`}
      label="Sababi. Ochiq safarlari va kelishuvlari ham bekor bo'ladi"
      className="danger"
      disabled={action.isPending}
      onSubmit={(reason) =>
        action.mutate({ path: `/api/v1/admin/users/${user.id}/block`, body: { reason } })
      }
    />
  );
}
