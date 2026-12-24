import { keepPreviousData, useQueries } from '@tanstack/react-query';
import { getJson } from '../../core/api/client';

const REFRESH_MS = 60_000;

/** Kun serverda Toshkent vaqti bo'yicha ajratilgan: "2026-12-24". */
export interface Day {
  date: string;
  count: number;
}

export interface Activity {
  title: string;
  /** Ro'yxat sahifasi va API'dagi nomi bir xil. */
  section: 'trips' | 'ride-requests' | 'bookings';
}

export const ACTIVITIES: Activity[] = [
  { title: "Haydovchi e'lonlari", section: 'trips' },
  { title: "Yo'lovchi e'lonlari", section: 'ride-requests' },
  { title: 'Kelishuvlar', section: 'bookings' },
];

export const useDailyCounts = (days: string) =>
  useQueries({
    queries: ACTIVITIES.map(({ section }) => ({
      queryKey: ['daily', section, days],
      queryFn: () => getJson<{ days: Day[] }>(`/api/v1/admin/${section}/daily?days=${days}`),
      placeholderData: keepPreviousData,
      refetchInterval: REFRESH_MS,
    })),
  });

/** `Date` orqali o'tkazilmaydi: brauzerning vaqt mintaqasi kunni surib yubormasin. */
export const formatDay = (date: string) => date.split('-').slice(1).reverse().join('.');

/** O'qning yuqori chegarasi: 2, 4, 10, 20, 40, 100 ... Yarmi ham doim butun son. */
export function axisTop(largest: number) {
  for (let unit = 1; ; unit *= 10) {
    const top = [2, 4, 10].map((step) => step * unit).find((step) => step >= largest);
    if (top) return top;
  }
}
