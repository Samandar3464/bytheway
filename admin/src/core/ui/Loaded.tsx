import { useQuery } from '@tanstack/react-query';
import type { ReactNode } from 'react';
import { getJson } from '../api/client';
import { ActionError } from './ActionError';

interface LoadedProps<T> {
  path: string;
  render: (item: T) => ReactNode;
}

/** Oyna ichida bitta yozuvni serverdan olib ko'rsatadi. */
export function Loaded<T>({ path, render }: LoadedProps<T>) {
  const { data, isPending, error } = useQuery({
    queryKey: [path],
    queryFn: () => getJson<T>(path),
  });
  if (isPending) return <p className="muted">Yuklanmoqda…</p>;
  if (error) return <ActionError error={error} />;
  return render(data);
}
