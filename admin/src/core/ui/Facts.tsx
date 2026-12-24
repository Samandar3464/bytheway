import type { ReactNode } from 'react';

/** Batafsil oynadagi "nomi: qiymati" ro'yxati. Bo'sh qiymat ko'rsatilmaydi. */
export function Facts({ items }: { items: Record<string, ReactNode> }) {
  return (
    <dl className="facts">
      {Object.entries(items)
        .filter(([, value]) => value !== null && value !== undefined)
        .map(([label, value]) => (
          <div key={label}>
            <dt>{label}</dt>
            <dd>{value}</dd>
          </div>
        ))}
    </dl>
  );
}
