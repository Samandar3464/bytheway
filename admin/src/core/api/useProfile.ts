import { useQuery } from '@tanstack/react-query';
import { getJson } from './client';
import { useSession } from './session';

export type Role = 'USER' | 'MODERATOR' | 'ADMIN';

interface Profile {
  firstName: string;
  lastName: string | null;
  role: Role;
}

/** Panelga kirgan odam. Roli faqat ko'rinish uchun: huquqni server har so'rovda tekshiradi. */
export function useProfile() {
  const session = useSession();
  return useQuery({
    queryKey: ['me'],
    queryFn: () => getJson<Profile>('/api/v1/me'),
    enabled: session !== null,
  });
}

/** Sozlama va administratorlar faqat bosh administratorga ochiq. */
export const useIsChief = () => useProfile().data?.role === 'ADMIN';
