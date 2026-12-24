import { type Day, formatDay } from './daily';

interface DailyChartProps {
  title: string;
  days: Day[];
  /** Yonma-yon grafiklar taqqoslanishi uchun o'q hammasida bir xil. */
  top: number;
}

/** Ustunlar faqat ko'rish uchun, aniq sonlar klaviatura va ekran o'quvchiga jadvalda beriladi. */
export function DailyChart({ title, days, top }: DailyChartProps) {
  const first = days[0];
  return (
    <>
      <div className="chart" aria-hidden="true">
        <div className="ticks">
          {[top, top / 2, 0].map((tick) => (
            <span key={tick}>{tick.toLocaleString('ru-RU')}</span>
          ))}
        </div>
        <div className="bars">
          {days.map(({ date, count }) => (
            <div key={date} className="bar">
              <span
                className={count > 0 ? 'fill' : undefined}
                style={{ height: `${(count / top) * 100}%` }}
              />
              <span className="tip">
                <strong>{count.toLocaleString('ru-RU')}</strong> {formatDay(date)}
              </span>
            </div>
          ))}
        </div>
        <div className="ends">
          <span>{first && formatDay(first.date)}</span>
          <span>Bugun</span>
        </div>
      </div>
      <details>
        <summary>Jadval</summary>
        <table aria-label={title}>
          <thead>
            <tr>
              <th scope="col">Kun</th>
              <th scope="col">Soni</th>
            </tr>
          </thead>
          <tbody>
            {days.toReversed().map(({ date, count }) => (
              <tr key={date}>
                <td>{formatDay(date)}</td>
                <td data-title="Soni">{count.toLocaleString('ru-RU')}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </details>
    </>
  );
}
