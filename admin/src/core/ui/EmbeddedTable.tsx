import { type ComponentProps, useState } from 'react';
import { PagedTable } from './PagedTable';

type EmbeddedTableProps<T> = Omit<ComponentProps<typeof PagedTable<T>>, 'page' | 'onPageChange'>;

/** Boshqa yozuv ichidagi ro'yxat. Sahifasi manzilda turmaydi: u yerda asosiy ro'yxatniki bor. */
export function EmbeddedTable<T>(props: EmbeddedTableProps<T>) {
  const [page, setPage] = useState(0);
  return <PagedTable<T> {...props} page={page} onPageChange={setPage} />;
}
