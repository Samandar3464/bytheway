import { type SubmitEvent, useState } from 'react';
import { ActionError } from '../../core/ui/ActionError';
import { Modal } from '../../core/ui/Modal';
import { useAdminAction } from '../../core/ui/useAdminAction';
import { type Setting, textOf } from './setting';

const MAX_REASON_LENGTH = 500;

export function ChangeSetting({ setting, onClose }: { setting: Setting; onClose: () => void }) {
  const { name, min, max } = setting;
  const { title, unit, effect, isWhole } = textOf(name);
  const [value, setValue] = useState(String(setting.value));
  const [reason, setReason] = useState('');
  const action = useAdminAction();

  const submit = (event: SubmitEvent) => {
    event.preventDefault();
    action.mutate(
      {
        path: `/api/v1/admin/settings/${name}/change`,
        body: { value: Number(value), reason: reason.trim() },
      },
      { onSuccess: onClose },
    );
  };
  return (
    <Modal title={title} onClose={onClose}>
      <p className="muted">{effect}</p>
      <form onSubmit={submit}>
        <label>
          Yangi qiymat, {unit} ({min} dan {max} gacha)
          <input
            type="number"
            required
            min={min}
            max={max}
            step={isWhole ? 1 : 'any'}
            value={value}
            onChange={(event) => setValue(event.target.value)}
          />
        </label>
        <label>
          Sababi, jurnalda qoladi
          <textarea
            rows={3}
            maxLength={MAX_REASON_LENGTH}
            value={reason}
            onChange={(event) => setReason(event.target.value)}
          />
        </label>
        <ActionError error={action.error} />
        <div className="actions end">
          <button type="button" onClick={onClose}>
            Orqaga
          </button>
          <button
            className="primary"
            disabled={!reason.trim() || Number(value) === setting.value || action.isPending}
          >
            Saqlash
          </button>
        </div>
      </form>
    </Modal>
  );
}
