import { useQuery } from '@tanstack/react-query';
import { postForJson } from '../api/client';

export interface GeoPoint {
  lat: number;
  lon: number;
}

/** Ko'cha, bino raqami va nomi. Koordinata ilovadagi kabi bu yerda ham ko'rsatilmaydi (ADR 0013). */
export function PlaceName({ point }: { point: GeoPoint }) {
  const { data, isPending } = useQuery({
    queryKey: ['place-name', point],
    queryFn: () => postForJson<{ name: string | null }>('/api/v1/place-names', point),
    staleTime: Infinity,
  });
  if (isPending) return <span className="muted">Joy nomi aniqlanmoqda…</span>;
  return <span>{data?.name ?? 'Xaritada belgilangan joy'}</span>;
}
