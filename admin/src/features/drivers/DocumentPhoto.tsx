import { useQuery } from '@tanstack/react-query';
import { useCallback, useState } from 'react';
import { getBlob } from '../../core/api/client';
import { ActionError } from '../../core/ui/ActionError';
import { Modal } from '../../core/ui/Modal';

/** Rasm token bilan olinadi, shuning uchun oddiy havola emas. Oyna yopilgach keshda qolmaydi. */
export function DocumentPhoto({ title, path }: { title: string; path: string }) {
  const [isEnlarged, setEnlarged] = useState(false);
  const photo = useQuery({ queryKey: [path], queryFn: () => getBlob(path), gcTime: 0 });

  return (
    <figure>
      <figcaption>{title}</figcaption>
      {photo.isPending && <p className="muted">Yuklanmoqda…</p>}
      <ActionError error={photo.error} />
      {photo.data && (
        <button className="plain" onClick={() => setEnlarged(true)}>
          <BlobImage blob={photo.data} alt={`${title}, kattalashtirish`} />
        </button>
      )}
      {photo.data && isEnlarged && (
        <Modal title={title} shape="wide" onClose={() => setEnlarged(false)}>
          <BlobImage blob={photo.data} alt={title} />
        </Modal>
      )}
    </figure>
  );
}

function BlobImage({ blob, alt }: { blob: Blob; alt: string }) {
  const show = useCallback(
    (image: HTMLImageElement) => {
      const url = URL.createObjectURL(blob);
      image.src = url;
      return () => URL.revokeObjectURL(url);
    },
    [blob],
  );
  return <img ref={show} alt={alt} />;
}
