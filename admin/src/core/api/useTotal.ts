import { useQuery } from '@tanstack/react-query';
import { getJson } from './client';
import type { Page } from './page';

const REFRESH_MS = 60_000;

/** Ro'yxatdagi yozuvlar soni, bir daqiqada bir yangilanadi. */
export const useTotal = (list: string) =>
  useQuery({
    queryKey: ['total', list],
    queryFn: async () => (await getJson<Page<unknown>>(`${list}&size=1`)).total,
    refetchInterval: REFRESH_MS,
  });
