import { formatPrice } from './format';

export function Price({ soums }: { soums: number }) {
  return <span className="price">{formatPrice(soums)}</span>;
}
