import { useQuery } from '@tanstack/react-query';
import { NavLink } from 'react-router';
import { getJson } from '../core/api/client';
import { useIsChief } from '../core/api/useProfile';
import type { Page } from '../core/api/page';
import { Icon, type IconName } from '../core/ui/Icon';

const REFRESH_MS = 60_000;

interface Section {
  to: string;
  text: string;
  icon: IconName;
  /** Administratorni kutayotgan yozuvlar ro'yxati, soni menyuda turadi. */
  waiting?: string;
  chiefOnly?: boolean;
}

const SECTIONS: Section[] = [
  {
    to: '/drivers',
    text: 'Haydovchi arizalari',
    icon: 'car',
    waiting: '/api/v1/admin/driver-verifications?status=PENDING',
  },
  {
    to: '/complaints',
    text: 'Shikoyatlar',
    icon: 'flag',
    waiting: '/api/v1/admin/complaints?status=OPEN',
  },
  { to: '/ratings', text: 'Baholar', icon: 'star' },
  { to: '/trips', text: 'Safarlar', icon: 'route' },
  { to: '/ride-requests', text: "Yo'lovchi e'lonlari", icon: 'megaphone' },
  { to: '/bookings', text: 'Kelishuvlar', icon: 'handshake' },
  { to: '/users', text: 'Foydalanuvchilar', icon: 'people' },
  { to: '/journal', text: 'Jurnal', icon: 'journal' },
  { to: '/administrators', text: 'Administratorlar', icon: 'key', chiefOnly: true },
  { to: '/settings', text: 'Sozlamalar', icon: 'sliders', chiefOnly: true },
];

export function SectionMenu() {
  const isChief = useIsChief();
  return (
    <nav aria-label="Bo'limlar">
      {SECTIONS.filter(({ chiefOnly }) => isChief || !chiefOnly).map(
        ({ to, text, icon, waiting }) => (
          <NavLink key={to} to={to}>
            <Icon name={icon} />
            <span>{text}</span> {waiting && <WaitingCount list={waiting} />}
          </NavLink>
        ),
      )}
    </nav>
  );
}

/** Son olinmasa, menyu shunchaki sonsiz qoladi: xatoni ro'yxatning o'zi ko'rsatadi. */
function WaitingCount({ list }: { list: string }) {
  const { data } = useQuery({
    queryKey: ['waiting', list],
    queryFn: () => getJson<Page<unknown>>(`${list}&size=1`),
    refetchInterval: REFRESH_MS,
  });
  return data && data.total > 0 ? <span className="count">{data.total}</span> : null;
}
