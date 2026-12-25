import { useQuery } from '@tanstack/react-query';
import { postForJson } from '../api/client';

export interface GeoPoint {
  lat: number;
  lon: number;
}

/** Ko'cha, bino raqami va nomi. Koordinata ilovadagi kabi bu yerda ham ko'rsatilmaydi (ADR 0013). */
export function PlaceName({ point }: { point: GeoPoint }) {
  const { data, isPending } = useQuery<{ name: string | null; complete: boolean }>({
    queryKey: ['place-name', point],
    queryFn: () => postForJson('/api/v1/place-names', point),
    // Ko'cha servisi javob bermagan bo'lsa, nom chala va keyin yana so'raladi
    staleTime: ({ state }) => (state.data?.complete ? Infinity : 0),
  });
  if (isPending) return <span className="muted">Joy nomi aniqlanmoqda…</span>;
  return <span>{data?.name ?? 'Xaritada belgilangan joy'}</span>;
}
