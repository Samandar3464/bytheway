import type { Person } from '../api/page';

export const formatTime = (instant: string) =>
  new Date(instant).toLocaleString('ru-RU', { dateStyle: 'short', timeStyle: 'short' });

export const describePerson = ({ name, phone }: Person) => `${name}, ${phone}`;
