import { useMutation } from '@tanstack/react-query';
import { useEffect, useState } from 'react';
import { getBlob } from '../../core/api/client';
import { ActionError } from '../../core/ui/ActionError';
import { Modal } from '../../core/ui/Modal';

/** Rasm token bilan olinadi, shuning uchun oddiy havola emas. Keshda ham qoldirilmaydi. */
export function DocumentButton({ text, path }: { text: string; path: string }) {
  const [photoUrl, setPhotoUrl] = useState<string | null>(null);
  const photo = useMutation({
    mutationFn: async () => setPhotoUrl(URL.createObjectURL(await getBlob(path))),
  });
  useEffect(
    () => () => {
      if (photoUrl) URL.revokeObjectURL(photoUrl);
    },
    [photoUrl],
  );

  const close = () => setPhotoUrl(null);
  return (
    <>
      <button disabled={photo.isPending} onClick={() => photo.mutate()}>
        {text}
      </button>
      <ActionError error={photo.error} />
      {photoUrl && (
        <Modal title={text} wide onClose={close}>
          <img src={photoUrl} alt={text} />
          <div className="actions end">
            <button onClick={close}>Yopish</button>
          </div>
        </Modal>
      )}
    </>
  );
}
