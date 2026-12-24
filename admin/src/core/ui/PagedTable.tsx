import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { type ReactNode, useEffect, useState } from 'react';
import { useNavigate } from 'react-router';
import { getJson } from '../api/client';
import type { Page } from '../api/page';
import { Modal } from './Modal';
import { Pager } from './Pager';

export interface Column<T> {
  title: string;
  render: (item: T) => ReactNode;
}

interface PagedTableProps<T> {
  path: string;
  params: Record<string, string>;
  page: number;
  onPageChange: (page: number) => void;
  emptyText: string;
  /** Birinchi ustun yozuvni ochadigan tugma bo'ladi. */
  columns: Column<T>[];
  idOf: (item: T) => string;
  /** Yozuv shu sahifaning o'zida ochiladi yoki o'z sahifasi bor. Berilmasa, qator bosilmaydi. */
  details?: { titleOf: (item: T) => string; render: (item: T) => ReactNode };
  linkTo?: (item: T) => string;
}

/** Ro'yxatning to'rt holati: yuklanmoqda, bo'sh, xato, ma'lumot. */
export function PagedTable<T>(props: PagedTableProps<T>) {
  const { path, params, page, onPageChange, emptyText, idOf, details, linkTo } = props;
  const [openId, setOpenId] = useState<string | null>(null);
  const navigate = useNavigate();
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

  // Ko'rib chiqilgan yozuv ro'yxatdan chiqsa, uning oynasi ham o'zi yopiladi
  const opened = list.data.items.find((item) => idOf(item) === openId);
  const open = linkTo
    ? (item: T) => void navigate(linkTo(item))
    : details && ((item: T) => setOpenId(idOf(item)));
  return (
    <section className="list" aria-busy={list.isPlaceholderData}>
      <Rows {...props} items={list.data.items} onOpen={open} />
      <Pager page={page} lastPage={lastPage} total={list.data.total} onChange={onPageChange} />
      {opened && details && (
        <Modal title={details.titleOf(opened)} shape="side" onClose={() => setOpenId(null)}>
          {details.render(opened)}
        </Modal>
      )}
    </section>
  );
}

interface RowsProps<T> extends Pick<PagedTableProps<T>, 'columns' | 'idOf'> {
  items: T[];
  onOpen?: (item: T) => void;
}

function Rows<T>({ items, columns, idOf, onOpen }: RowsProps<T>) {
  return (
    <table>
      <thead>
        <tr>
          {columns.map(({ title }) => (
            <th key={title} scope="col">
              {title}
            </th>
          ))}
        </tr>
      </thead>
      <tbody>
        {items.map((item) => (
          <tr
            key={idOf(item)}
            className={onOpen && 'opens'}
            onClick={onOpen && (() => onOpen(item))}
          >
            {columns.map(({ title, render }, index) => (
              // Telefonda jadval kartaga aylanadi, ustun nomi shu yerdan olinadi
              <td key={title} data-title={title}>
                {index === 0 && onOpen ? (
                  <button className="plain">{render(item)}</button>
                ) : (
                  render(item)
                )}
              </td>
            ))}
          </tr>
        ))}
      </tbody>
    </table>
  );
}
