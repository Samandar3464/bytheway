import { Link } from 'react-router';
import { useTotal } from '../../core/api/useTotal';
import { useListParams } from '../../core/ui/useListParams';
import { DailyChart } from './DailyChart';
import { ACTIVITIES, type Activity, axisTop, type Day, useDailyCounts } from './daily';

const PERIODS = ['7', '30'];

const NOW = [
  {
    title: 'Kutayotgan arizalar',
    to: '/drivers?status=PENDING',
    list: '/api/v1/admin/driver-verifications?status=PENDING',
  },
  {
    title: 'Ochiq shikoyatlar',
    to: '/complaints?status=OPEN',
    list: '/api/v1/admin/complaints?status=OPEN',
  },
  {
    title: "Yo'ldagi safarlar",
    to: '/trips?status=ACTIVE',
    list: '/api/v1/admin/trips?status=ACTIVE',
  },
];

export function DashboardPage() {
  const { filter, setFilter } = useListParams('days');
  const period = PERIODS.find((days) => days === filter) ?? '7';
  return (
    <>
      <h1>Bosh sahifa</h1>
      <div className="tiles">
        {NOW.map((tile) => (
          <NowTile key={tile.to} {...tile} />
        ))}
      </div>
      <div className="segments" role="group" aria-label="Davr">
        {PERIODS.map((days) => (
          <button key={days} aria-pressed={days === period} onClick={() => setFilter(days)}>
            {days} kun
          </button>
        ))}
      </div>
      <ActivityCharts period={period} />
    </>
  );
}

function NowTile({ title, to, list }: (typeof NOW)[number]) {
  const { data, isError } = useTotal(list);
  return (
    <Link className="card tile" to={to}>
      <span className="muted">{title}</span>{' '}
      <strong className="figure">{data?.toLocaleString('ru-RU') ?? (isError ? '—' : '…')}</strong>
      {isError && <span className="error">Soni olinmadi</span>}
    </Link>
  );
}

function ActivityCharts({ period }: { period: string }) {
  const counts = useDailyCounts(period);
  const failed = counts.find(({ isError }) => isError);
  if (failed) {
    return (
      <div className="state">
        <p className="error" role="alert">
          {failed.error?.message}
        </p>
        <button onClick={() => counts.forEach((count) => void count.refetch())}>
          Qayta urinish
        </button>
      </div>
    );
  }
  if (counts.some(({ isPending }) => isPending)) {
    return <p className="state muted">Yuklanmoqda…</p>;
  }
  const daily = counts.map(({ data }) => data?.days ?? []);
  const top = axisTop(Math.max(...daily.flat().map(({ count }) => count)));
  return (
    <section
      className="tiles list"
      aria-label="Kunlik sonlar"
      aria-busy={counts.some(({ isPlaceholderData }) => isPlaceholderData)}
    >
      {ACTIVITIES.map((activity, index) => (
        <ActivityCard key={activity.section} {...activity} days={daily[index] ?? []} top={top} />
      ))}
    </section>
  );
}

function ActivityCard({ title, section, days, top }: Activity & { days: Day[]; top: number }) {
  const total = days.reduce((sum, { count }) => sum + count, 0);
  const today = days.at(-1)?.count ?? 0;
  return (
    <article className="card">
      <Link className="tile" to={`/${section}`}>
        <span className="muted">{title}, bugun</span>{' '}
        <strong className="figure">{today.toLocaleString('ru-RU')}</strong>{' '}
        <span className="muted">
          {days.length} kunda jami {total.toLocaleString('ru-RU')}
        </span>
      </Link>
      <DailyChart title={title} days={days} top={top} />
    </article>
  );
}
