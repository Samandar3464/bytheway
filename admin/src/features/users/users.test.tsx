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
  createdAt: '2026-12-01T08:00:00Z',
  ...overrides,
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

  it('searches users from any section', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: () => pageOf([person({})]),
    });
    const user = openPanel('/complaints');

    await user.type(await screen.findByRole('searchbox'), 'Bobur{Enter}');

    expect(await screen.findByRole('heading', { name: 'Foydalanuvchilar' })).toBeVisible();
    expect(backend.sentTo(LIST).at(-1)?.query.get('query')).toBe('Bobur');
  });

  it('unblocks a blocked user', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: () =>
        pageOf([
          person({ status: 'BLOCKED', blockReason: 'Spam', blockedAt: '2026-12-10T08:00:00Z' }),
        ]),
      [`POST ${LIST}/u1/unblock`]: () => ({ body: {} }),
    });
    const user = openPanel('/users');

    await user.click(await screen.findByRole('button', { name: /Bobur/ }));
    expect(screen.getByText('Spam')).toBeVisible();
    await user.click(screen.getByRole('button', { name: 'Blokdan chiqarish' }));

    expect(backend.sentTo(`${LIST}/u1/unblock`)).toHaveLength(1);
  });

  it('does not offer to block an administrator', async () => {
    fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: () => pageOf([person({ role: 'ADMIN' })]),
    });
    const user = openPanel('/users');

    await user.click(await screen.findByRole('button', { name: /Bobur/ }));
    expect(within(screen.getByRole('dialog')).getByText('Administrator')).toBeVisible();
    expect(screen.queryByRole('button', { name: 'Bloklash' })).not.toBeInTheDocument();
  });
});
