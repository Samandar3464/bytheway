import { ActionError } from './ActionError';
import { ReasonButton } from './ReasonButton';
import { useAdminAction } from './useAdminAction';

interface CancelActionProps {
  text: string;
  title: string;
  /** Amal kimga ta'sir qilishi: administrator uni sabab yozayotganda ko'radi. */
  label: string;
  path: string;
}

/** Odamning yozuvini uning o'rniga to'xtatish. Sababi jurnalda qoladi. */
export function CancelAction({ text, title, label, path }: CancelActionProps) {
  const action = useAdminAction();
  return (
    <>
      <div className="actions end">
        <ReasonButton
          text={text}
          title={title}
          label={label}
          className="danger"
          disabled={action.isPending}
          onSubmit={(reason) => action.mutate({ path, body: { reason } })}
        />
      </div>
      <ActionError error={action.error} />
    </>
  );
}
