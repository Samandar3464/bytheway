import { screen, within } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { admin, fakeBackend, pageOf } from '../../test/fakeBackend';
import { openPanel } from '../../test/openPanel';

const LIST = '/api/v1/admin/users';
const person = (overrides: object) => ({
  id: 'u1',
  name: 'Bobur',
  phone: '+998901112233',
  role: 'USER',
  status: 'ACTIVE',
  blockReason: null,
  blockedAt: null,
  birthDate: '1998-05-01',
  photoId: null,
  language: 'UZ',
  createdAt: '2026-12-01T08:00:00Z',
  ...overrides,
});

const userPage = (user: object) => ({
  'GET /api/v1/me': admin,
  [`GET ${LIST}/u1`]: () => ({ body: user }),
  [`GET ${LIST}/u1/rating`]: () => ({ body: { rating: null } }),
  [`GET ${LIST}/u1/driver-verification`]: () => ({ body: { application: null } }),
  'GET /api/v1/admin/bookings': () => pageOf([]),
});

describe('users', () => {
  it('searches from the first page', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: () => pageOf([person({})], { total: 60 }),
    });
    const user = openPanel('/users?page=3');

    await user.type(await screen.findByRole('searchbox'), '+99890{Enter}');

    await screen.findByText(/^1 \/ 3/);
    const last = backend.sentTo(LIST).at(-1)?.query;
    expect(last?.get('query')).toBe('+99890');
    expect(last?.get('page')).toBe('0');
  });

  it('offers the search only in the users section', async () => {
    fakeBackend({
      'GET /api/v1/me': admin,
      'GET /api/v1/admin/complaints': () => pageOf([]),
      [`GET ${LIST}`]: () => pageOf([person({})]),
    });
    const user = openPanel('/complaints');

    expect(await screen.findByRole('heading', { name: 'Shikoyatlar' })).toBeVisible();
    expect(screen.queryByRole('searchbox')).not.toBeInTheDocument();
    await user.click(screen.getByRole('link', { name: 'Foydalanuvchilar' }));

    expect(await screen.findByRole('searchbox')).toBeVisible();
  });

  it('unblocks a blocked user on their page', async () => {
    const blocked = person({
      status: 'BLOCKED',
      blockReason: 'Spam',
      blockedAt: '2026-12-10T08:00:00Z',
    });
    const backend = fakeBackend({
      ...userPage(blocked),
      [`GET ${LIST}`]: () => pageOf([blocked]),
      [`POST ${LIST}/u1/unblock`]: () => ({ body: {} }),
    });
    const user = openPanel('/users');

    await user.click(await screen.findByRole('button', { name: /Bobur/ }));
    expect(await screen.findByText('Spam')).toBeVisible();
    await user.click(screen.getByRole('button', { name: 'Blokdan chiqarish' }));

    expect(backend.sentTo(`${LIST}/u1/unblock`)).toHaveLength(1);
  });

  it('does not offer to block an administrator', async () => {
    fakeBackend(userPage(person({ role: 'ADMIN' })));
    openPanel('/users/u1');

    expect(await screen.findByText('Bosh administrator')).toBeVisible();
    expect(screen.queryByRole('button', { name: 'Bloklash' })).not.toBeInTheDocument();
  });

  it('gathers what is known about the user', async () => {
    const backend = fakeBackend({
      ...userPage(person({})),
      [`GET ${LIST}/u1/rating`]: () => ({ body: { rating: { average: 4.8, count: 12 } } }),
      'GET /api/v1/admin/trips': () => pageOf([]),
      [`GET ${LIST}/u1/ratings`]: () =>
        pageOf([
          {
            bookingId: 'b1',
            author: { id: 'u2', name: 'Dilnoza', phone: '+998902223344' },
            score: 2,
            comment: 'Kech qoldi',
            createdAt: '2026-12-20T08:00:00Z',
          },
        ]),
    });
    const user = openPanel('/users/u1');

    expect(await screen.findByText(/4\.8 \(12\)/)).toBeVisible();
    expect(await screen.findByText('Haydovchilikka ariza bermagan.')).toBeVisible();
    await user.click(screen.getByRole('button', { name: 'Safarlari' }));
    expect(await screen.findByText("Bunday safar yo'q.")).toBeVisible();
    await user.click(screen.getByRole('button', { name: 'Baholar' }));
    expect(await screen.findByText('Kech qoldi')).toBeVisible();

    expect(backend.sentTo('/api/v1/admin/bookings')[0]?.query.get('userId')).toBe('u1');
    expect(backend.sentTo('/api/v1/admin/trips')[0]?.query.get('driverId')).toBe('u1');
  });

  it('removes a photo and revokes the driver permission with a reason', async () => {
    const revoke = '/api/v1/admin/driver-verifications/v1/revoke';
    const backend = fakeBackend({
      ...userPage(person({ photoId: 'p1' })),
      [`GET ${LIST}/u1/driver-verification`]: () => ({
        body: {
          application: {
            verification: {
              id: 'v1',
              status: 'APPROVED',
              vehicle: { model: 'Cobalt', plate: '01A123BC', color: 'oq', seats: 4 },
              submittedAt: '2026-12-20T08:00:00Z',
              rejectionReason: null,
            },
            driver: person({}),
          },
        },
      }),
      [`POST ${LIST}/u1/remove-photo`]: () => ({ body: {} }),
      [`POST ${revoke}`]: () => ({ body: {} }),
    });
    const user = openPanel('/users/u1');

    for (const text of ['Rasmni olib tashlash', 'Ruxsatni qaytarib olish']) {
      await user.click(await screen.findByRole('button', { name: text }));
      const dialog = within(screen.getByRole('dialog'));
      await user.type(dialog.getByRole('textbox'), 'Begona rasm');
      await user.click(dialog.getByRole('button', { name: text }));
    }

    for (const path of [`${LIST}/u1/remove-photo`, revoke]) {
      expect(backend.sentTo(path)[0]?.body).toEqual({ reason: 'Begona rasm' });
    }
  });

  it('explains that the user does not exist', async () => {
    fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}/u1`]: () => ({ status: 404, body: { detail: 'Foydalanuvchi topilmadi' } }),
    });
    openPanel('/users/u1');

    expect(await screen.findByRole('alert')).toHaveTextContent('Foydalanuvchi topilmadi');
  });
});
