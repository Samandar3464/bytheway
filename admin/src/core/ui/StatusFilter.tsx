import type { Status } from './Badge';

interface StatusFilterProps {
  options: Record<string, Status>;
  /** Berilsa, holatni tanlamasdan hammasini ko'rsatish tugmasi ham chiqadi. */
  allText?: string;
  value: string;
  onChange: (value: string) => void;
}

export function StatusFilter({ options, allText, value, onChange }: StatusFilterProps) {
  return (
    <div className="segments" role="group" aria-label="Holat">
      {allText && (
        <button aria-pressed={value === ''} onClick={() => onChange('')}>
          {allText}
        </button>
      )}
      {Object.entries(options).map(([status, { text }]) => (
        <button key={status} aria-pressed={status === value} onClick={() => onChange(status)}>
          {text}
        </button>
      ))}
    </div>
  );
}
