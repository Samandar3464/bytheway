import { useSearchParams } from 'react-router';

/** Filtr va sahifa manzilda turadi: yangilash va "orqaga" tugmasi ro'yxatni yo'qotmaydi. */
export function useListParams(filterName: string, fallback = '') {
  const [params, setParams] = useSearchParams();
  const filter = params.get(filterName) ?? fallback;
  const page = Math.max(0, Number.parseInt(params.get('page') ?? '1', 10) - 1 || 0);

  return {
    filter,
    page,
    setFilter: (value: string) =>
      setParams((current) => {
        const updated = new URLSearchParams(current);
        updated.delete('page');
        if (value) updated.set(filterName, value);
        else updated.delete(filterName);
        return updated;
      }),
    setPage: (next: number) =>
      setParams((current) => {
        const updated = new URLSearchParams(current);
        updated.set('page', String(next + 1));
        return updated;
      }),
  };
}
