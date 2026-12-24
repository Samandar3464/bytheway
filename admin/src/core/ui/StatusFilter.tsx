import type { Status } from './Badge';

interface StatusFilterProps {
  options: Record<string, Status>;
  value: string;
  onChange: (value: string) => void;
}

export function StatusFilter({ options, value, onChange }: StatusFilterProps) {
  return (
    <div className="segments" role="group" aria-label="Holat">
      {Object.entries(options).map(([status, { text }]) => (
        <button key={status} aria-pressed={status === value} onClick={() => onChange(status)}>
          {text}
        </button>
      ))}
    </div>
  );
}
