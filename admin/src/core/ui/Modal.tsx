import { type ReactNode, useEffect, useRef } from 'react';
import { Icon } from './Icon';

interface ModalProps {
  title: string;
  /** `wide` rasm uchun, `side` ro'yxatdagi yozuvning batafsil oynasi uchun. */
  shape?: 'wide' | 'side';
  onClose: () => void;
  children: ReactNode;
}

export function Modal({ title, shape, onClose, children }: ModalProps) {
  const dialog = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const element = dialog.current;
    element?.showModal();
    return () => element?.close();
  }, []);

  return (
    <dialog
      ref={dialog}
      className={shape}
      aria-label={title}
      onCancel={(event) => {
        // Ichkaridagi oynaning Esc tugmasi tashqaridagisini ham yopmasin
        if (event.target === event.currentTarget) onClose();
      }}
    >
      <header>
        <h2>{title}</h2>
        {shape && (
          <button type="button" className="plain" aria-label="Oynani yopish" onClick={onClose}>
            <Icon name="close" />
          </button>
        )}
      </header>
      {children}
    </dialog>
  );
}
