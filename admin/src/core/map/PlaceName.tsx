import { useQuery } from '@tanstack/react-query';
import { postForJson } from '../api/client';

export interface GeoPoint {
  lat: number;
  lon: number;
}

const COORDINATE_DIGITS = 4;

/** Yaqin ko'cha nomi. Nom topilmasa yoki servis ishlamasa, koordinataning o'zi qoladi. */
export function PlaceName({ point }: { point: GeoPoint }) {
  const { data } = useQuery({
    queryKey: ['place-name', point],
    queryFn: () => postForJson<{ name: string | null }>('/api/v1/place-names', point),
    staleTime: Infinity,
  });
  if (data?.name) return <span>{data.name}</span>;
  return (
    <span className="mono">
      {point.lat.toFixed(COORDINATE_DIGITS)}, {point.lon.toFixed(COORDINATE_DIGITS)}
    </span>
  );
}
