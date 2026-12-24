import { screen, within } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { admin, fakeBackend, pageOf } from '../../test/fakeBackend';
import { openPanel } from '../../test/openPanel';

const JOURNAL = '/api/v1/admin/actions';
const at = '2026-12-20T08:00:00Z';
const moderator = { id: 'a1', name: 'Aziza Karimova', phone: '+998901000000' };
const driver = { id: 'u1', name: 'Jasur', phone: '+998901112233' };
const passenger = { id: 'u2', name: 'Madina', phone: '+998902223344' };

const cancelled = {
  id: 'j1',
  action: 'BOOKING_CANCELLED',
  admin: moderator,
  targetId: 'b1',
  person: null,
  reason: 'Soxta kelishuv',
  createdAt: at,
};
const blocked = { ...cancelled, id: 'j2', action: 'USER_BLOCKED', targetId: 'u1', person: driver };
const booking = {
  id: 'b1',
  status: 'CANCELLED',
  tripId: 't1',
  rideRequestId: 'r1',
  driver,
  passenger,
  pricePerPerson: 12000,
  partySize: 2,
  pickup: { lat: 41.3, lon: 69.25 },
  dropoff: { lat: 41.31, lon: 69.28 },
  pickupAt: at,
  createdAt: at,
};

const backendWithJournal = () =>
  fakeBackend({
    'GET /api/v1/me': admin,
    [`GET ${JOURNAL}`]: () => pageOf([cancelled, blocked]),
    'GET /api/v1/admin/bookings/b1': () => ({ body: booking }),
    'GET /api/v1/admin/offers': () => pageOf([]),
  });

describe('journal', () => {
  it('shows who did what and why, and opens what it was done to', async () => {
    backendWithJournal();
    const user = openPanel('/journal');

    await user.click(await screen.findByRole('button', { name: 'Kelishuvni bekor qildi' }));
    const details = within(screen.getByRole('dialog', { name: /^Amal/ }));

    expect(details.getByRole('link', { name: /Aziza Karimova/ })).toBeVisible();
    expect(details.getByText('Soxta kelishuv')).toBeVisible();
    expect(await details.findByRole('link', { name: /Madina/ })).toBeVisible();
    // Bekor qilingan kelishuvni yana bekor qilib bo'lmaydi
    expect(details.queryByRole('button', { name: 'Kelishuvni bekor qilish' })).toBeNull();
  });

  it('names the changed setting', async () => {
    fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${JOURNAL}`]: () =>
        pageOf([
          {
            ...cancelled,
            action: 'SETTING_CHANGED',
            targetId: null,
            change: 'TIME_WINDOW_MINUTES: 10 → 15',
          },
        ]),
    });
    openPanel('/journal');

    expect(await screen.findByText('Vaqt oynasi: 10 → 15 daqiqa')).toBeVisible();
  });

  it('filters by the kind of action', async () => {
    const backend = backendWithJournal();
    const user = openPanel('/journal');

    await user.selectOptions(await screen.findByRole('combobox', { name: 'Amal' }), 'Blokladi');

    expect(backend.sentTo(JOURNAL).at(-1)?.query.get('action')).toBe('USER_BLOCKED');
  });
});

describe('ratings', () => {
  it('starts with low ratings and can show all', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      'GET /api/v1/admin/ratings': () =>
        pageOf([
          {
            bookingId: 'b1',
            author: passenger,
            rated: driver,
            score: 1,
            comment: 'Juda kech keldi',
            createdAt: at,
          },
        ]),
      'GET /api/v1/admin/bookings/b1': () => ({ body: booking }),
    });
    const user = openPanel('/ratings');

    await user.click(await screen.findByRole('button', { name: /Jasur/ }));
    const details = within(screen.getByRole('dialog', { name: 'Jasur: 1 ball' }));
    expect(details.getByText('Juda kech keldi')).toBeVisible();
    expect(await details.findByRole('link', { name: /Madina/ })).toBeVisible();

    await user.click(screen.getByRole('button', { name: 'Hammasi' }));
    const limits = backend
      .sentTo('/api/v1/admin/ratings')
      .map(({ query }) => query.get('maxScore'));
    expect(limits).toEqual(['2', '5']);
  });
});
