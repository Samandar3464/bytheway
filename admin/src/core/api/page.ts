export interface Page<T> {
  items: T[];
  page: number;
  size: number;
  total: number;
}

export interface Person {
  id: string;
  name: string;
  phone: string;
}
