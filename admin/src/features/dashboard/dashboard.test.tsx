import { screen, within } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { fakeBackend, moderator, pageOf } from '../../test/fakeBackend';
import { openPanel } from '../../test/openPanel';
import { axisTop } from './daily';

const TRIPS = '/api/v1/admin/trips/daily';
const daily = (...counts: number[]) => ({
  body: { days: counts.map((count, index) => ({ date: `2026-12-${22 + index}`, count })) },
});
const backendWith = (handlers: Parameters<typeof fakeBackend>[0] = {}) =>
  fakeBackend({
    'GET /api/v1/me': moderator,
    'GET /api/v1/admin/driver-verifications': () => pageOf([], { total: 4 }),
    'GET /api/v1/admin/complaints': () => pageOf([], { total: 2 }),
    'GET /api/v1/admin/trips': () => pageOf([], { total: 6 }),
    [`GET ${TRIPS}`]: () => daily(12, 0, 5),
    'GET /api/v1/admin/ride-requests/daily': () => daily(0, 0, 0),
    'GET /api/v1/admin/bookings/daily': () => daily(1, 2, 3),
    ...handlers,
  });

describe('dashboard', () => {
  it('opens first and leads to the waiting work', async () => {
    const backend = backendWith();
    const user = openPanel('/');

    const active = await screen.findByRole('link', { name: "Yo'ldagi safarlar 6" });
    expect(await screen.findByRole('link', { name: 'Ochiq shikoyatlar 2' })).toBeVisible();
    await user.click(active);

    expect(await screen.findByRole('heading', { name: 'Safarlar' })).toBeVisible();
    expect(backend.listed('/api/v1/admin/trips')[0]?.query.get('status')).toBe('ACTIVE');
  });

  it("shows today's number, the total and every day", async () => {
    backendWith();
    const user = openPanel('/');

    const trips = await screen.findByRole('link', { name: /Haydovchi e'lonlari, bugun/ });
    expect(trips).toHaveTextContent('bugun 5 3 kunda jami 17');
    await user.click(screen.getAllByText('Jadval')[0]!);
    const rows = within(screen.getByRole('table', { name: "Haydovchi e'lonlari" }));
    expect(rows.getByRole('row', { name: '22.12 12' })).toBeVisible();
  });

  it('asks for the chosen period', async () => {
    const backend = backendWith();
    const user = openPanel('/');

    await user.click(await screen.findByRole('button', { name: '30 kun' }));

    expect(backend.sentTo(TRIPS).map(({ query }) => query.get('days'))).toEqual(['7', '30']);
    expect(screen.getByRole('button', { name: '30 kun' })).toHaveAttribute('aria-pressed', 'true');
  });

  it('offers to retry when the numbers do not load', async () => {
    let broken = true;
    backendWith({
      [`GET ${TRIPS}`]: () =>
        broken ? { status: 400, body: { detail: 'Xato' } } : daily(12, 0, 5),
    });
    const user = openPanel('/');

    const retry = await screen.findByRole('button', { name: 'Qayta urinish' });
    broken = false;
    await user.click(retry);

    expect(await screen.findByText(/jami 17/)).toBeVisible();
  });

  it.each([
    [0, 2],
    [3, 4],
    [10, 10],
    [11, 20],
    [401, 1000],
  ])('fits %i under the round axis top %i', (largest, top) => {
    expect(axisTop(largest)).toBe(top);
  });
});
