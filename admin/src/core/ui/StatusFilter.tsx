interface StatusFilterProps {
  options: Record<string, string>;
  value: string;
  onChange: (value: string) => void;
}

export function StatusFilter({ options, value, onChange }: StatusFilterProps) {
  return (
    <div className="segments" role="group" aria-label="Holat">
      {Object.entries(options).map(([status, label]) => (
        <button key={status} aria-pressed={status === value} onClick={() => onChange(status)}>
          {label}
        </button>
      ))}
    </div>
  );
}
