interface PagerProps {
  page: number;
  lastPage: number;
  total: number;
  onChange: (page: number) => void;
}

export function Pager({ page, lastPage, total, onChange }: PagerProps) {
  return (
    <nav className="pager" aria-label="Sahifalar">
      <span className="muted">
        {page + 1} / {lastPage + 1}, jami {total}
      </span>
      {lastPage > 0 && (
        <>
          <button disabled={page === 0} onClick={() => onChange(page - 1)}>
            Oldingi
          </button>
          <button disabled={page >= lastPage} onClick={() => onChange(page + 1)}>
            Keyingi
          </button>
        </>
      )}
    </nav>
  );
}
