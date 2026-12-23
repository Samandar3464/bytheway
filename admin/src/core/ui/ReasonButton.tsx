import { type SubmitEvent, useState } from 'react';
import { Modal } from './Modal';

const MAX_REASON_LENGTH = 500;

interface ReasonButtonProps {
  text: string;
  title: string;
  label: string;
  className?: string;
  disabled: boolean;
  onSubmit: (reason: string) => void;
}

/** Sababi yozilmaguncha bajarilmaydigan amal. */
export function ReasonButton({
  text,
  title,
  label,
  className,
  disabled,
  onSubmit,
}: ReasonButtonProps) {
  const [isOpen, setOpen] = useState(false);
  const [reason, setReason] = useState('');

  const close = () => {
    setOpen(false);
    setReason('');
  };
  const submit = (event: SubmitEvent) => {
    event.preventDefault();
    onSubmit(reason.trim());
    close();
  };

  return (
    <>
      <button className={className} disabled={disabled} onClick={() => setOpen(true)}>
        {text}
      </button>
      {isOpen && (
        <Modal title={title} onClose={close}>
          <form onSubmit={submit}>
            <label>
              {label}
              <textarea
                rows={4}
                maxLength={MAX_REASON_LENGTH}
                value={reason}
                onChange={(event) => setReason(event.target.value)}
              />
            </label>
            <div className="actions end">
              <button type="button" onClick={close}>
                Orqaga
              </button>
              <button className="primary" disabled={!reason.trim()}>
                {text}
              </button>
            </div>
          </form>
        </Modal>
      )}
    </>
  );
}
