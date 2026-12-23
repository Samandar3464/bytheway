import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { type ReactNode, useEffect } from 'react';
import { getJson } from '../api/client';
import type { Page } from '../api/page';

interface PagedListProps<T> {
  path: string;
  params: Record<string, string>;
  page: number;
  onPageChange: (page: number) => void;
  emptyText: string;
  renderItem: (item: T) => ReactNode;
}

/** Ro'yxatning to'rt holati: yuklanmoqda, bo'sh, xato, ma'lumot. */
export function PagedList<T>({
  path,
  params,
  page,
  onPageChange,
  emptyText,
  renderItem,
}: PagedListProps<T>) {
  const list = useQuery({
    queryKey: [path, params, page],
    queryFn: () =>
      getJson<Page<T>>(`${path}?${new URLSearchParams({ ...params, page: String(page) })}`),
    placeholderData: keepPreviousData,
  });
  const lastPage = list.data ? Math.max(0, Math.ceil(list.data.total / list.data.size) - 1) : page;

  // Oxirgi sahifadagi yagona yozuv ko'rib chiqilsa, sahifa bo'shab qoladi
  const isPastEnd = !list.isPlaceholderData && page > lastPage;
  useEffect(() => {
    if (isPastEnd) onPageChange(lastPage);
  }, [isPastEnd, lastPage, onPageChange]);

  if (list.isError) {
    return (
      <div className="state">
        <p className="error" role="alert">
          {list.error.message}
        </p>
        <button onClick={() => void list.refetch()}>Qayta urinish</button>
      </div>
    );
  }
  if (list.isPending || isPastEnd) return <p className="state muted">Yuklanmoqda…</p>;
  if (list.data.items.length === 0) return <p className="state muted">{emptyText}</p>;
  return (
    <section className="list" aria-busy={list.isPlaceholderData}>
      {list.data.items.map(renderItem)}
      {lastPage > 0 && (
        <nav className="pager" aria-label="Sahifalar">
          <button disabled={page === 0} onClick={() => onPageChange(page - 1)}>
            Oldingi
          </button>
          <span className="muted">
            {page + 1} / {lastPage + 1}, jami {list.data.total}
          </span>
          <button disabled={page >= lastPage} onClick={() => onPageChange(page + 1)}>
            Keyingi
          </button>
        </nav>
      )}
    </section>
  );
}
