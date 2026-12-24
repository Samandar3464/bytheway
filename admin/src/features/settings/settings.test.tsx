import { screen, within } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { admin, fakeBackend, moderator, pageOf } from '../../test/fakeBackend';
import { openPanel } from '../../test/openPanel';

const SETTINGS = '/api/v1/admin/settings';
const CHANGE = `${SETTINGS}/TIME_WINDOW_MINUTES/change`;

const openForm = async (user: ReturnType<typeof openPanel>) => {
  await user.click(await screen.findByRole('button', { name: "Vaqt oynasi: o'zgartirish" }));
  return within(screen.getByRole('dialog', { name: 'Vaqt oynasi' }));
};

describe('settings', () => {
  it('saves a new value with its reason', async () => {
    let value = 10;
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${SETTINGS}`]: () => ({
        body: { items: [{ name: 'TIME_WINDOW_MINUTES', value, min: 1, max: 120 }] },
      }),
      'GET /api/v1/admin/map-usage': () => ({ body: { usersToday: 321 } }),
      [`POST ${CHANGE}`]: () => {
        value = 15;
        return { status: 204 };
      },
    });
    const user = openPanel('/settings');
    expect(await screen.findByText('321')).toBeVisible();

    const form = await openForm(user);
    const save = form.getByRole('button', { name: 'Saqlash' });
    await user.clear(form.getByRole('spinbutton'));
    await user.type(form.getByRole('spinbutton'), '15');
    expect(save).toBeDisabled();
    await user.type(form.getByRole('textbox'), 'Mos haydovchi kam');
    await user.click(save);

    expect(await screen.findByText('15')).toBeVisible();
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
    expect(backend.sentTo(CHANGE)[0]?.body).toEqual({ value: 15, reason: 'Mos haydovchi kam' });
  });

  it('keeps the form open when the server refuses the value', async () => {
    fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${SETTINGS}`]: () => ({
        body: { items: [{ name: 'TIME_WINDOW_MINUTES', value: 10, min: 1, max: 120 }] },
      }),
      [`POST ${CHANGE}`]: () => ({ status: 400, body: { detail: "Qiymat to'g'ri kelmaydi" } }),
    });
    const user = openPanel('/settings');

    const form = await openForm(user);
    await user.type(form.getByRole('spinbutton'), '0');
    await user.type(form.getByRole('textbox'), 'Sinov');
    await user.click(form.getByRole('button', { name: 'Saqlash' }));

    expect(await form.findByText("Qiymat to'g'ri kelmaydi")).toBeVisible();
    expect(form.getByRole('textbox')).toHaveValue('Sinov');
  });
});

describe('administrators', () => {
  const person = (role: string) => ({
    id: 'u1',
    name: 'Bobur',
    phone: '+998901112233',
    role,
    status: 'ACTIVE',
    birthDate: null,
    photoId: null,
    language: 'UZ',
    blockReason: null,
    blockedAt: null,
    createdAt: '2026-12-01T08:00:00Z',
  });
  const userPage = {
    'GET /api/v1/admin/users/u1/rating': () => ({ body: { rating: null } }),
    'GET /api/v1/admin/users/u1/driver-verification': () => ({ body: { application: null } }),
    'GET /api/v1/admin/bookings': () => pageOf([]),
  };

  it('lists administrators and dismisses a moderator', async () => {
    let role = 'MODERATOR';
    const dismiss = '/api/v1/admin/administrators/u1/dismiss';
    const backend = fakeBackend({
      ...userPage,
      'GET /api/v1/me': admin,
      'GET /api/v1/admin/administrators': () => pageOf([person(role)]),
      'GET /api/v1/admin/users/u1': () => ({ body: person(role) }),
      [`POST ${dismiss}`]: () => {
        role = 'USER';
        return { body: {} };
      },
    });
    const user = openPanel('/administrators');

    await user.click(await screen.findByRole('button', { name: /Bobur/ }));
    await user.click(await screen.findByRole('button', { name: 'Moderatorlikdan olish' }));
    const dialog = within(screen.getByRole('dialog'));
    await user.type(dialog.getByRole('textbox'), 'Ishdan ketdi');
    await user.click(dialog.getByRole('button', { name: 'Moderatorlikdan olish' }));

    expect(await screen.findByRole('button', { name: 'Moderator qilish' })).toBeVisible();
    expect(backend.sentTo(dismiss)[0]?.body).toEqual({ reason: 'Ishdan ketdi' });
  });

  it('lets a moderator work without settings and appointments', async () => {
    fakeBackend({
      ...userPage,
      'GET /api/v1/me': moderator,
      'GET /api/v1/admin/users/u1': () => ({ body: person('USER') }),
    });
    openPanel('/users/u1');

    expect(await screen.findByRole('button', { name: 'Bloklash' })).toBeVisible();
    expect(screen.getByRole('link', { name: 'Jurnal' })).toBeVisible();
    expect(screen.queryByRole('link', { name: 'Sozlamalar' })).not.toBeInTheDocument();
    expect(screen.queryByRole('link', { name: 'Administratorlar' })).not.toBeInTheDocument();
    expect(screen.queryByRole('button', { name: 'Moderator qilish' })).not.toBeInTheDocument();
  });

  it('filters found users by status without losing the search', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      'GET /api/v1/admin/users': () => pageOf([person('USER')]),
    });
    const user = openPanel('/users?query=Bobur');

    await user.click(await screen.findByRole('button', { name: 'Bloklangan' }));

    const last = backend.sentTo('/api/v1/admin/users').at(-1)?.query;
    expect(last?.get('status')).toBe('BLOCKED');
    expect(last?.get('query')).toBe('Bobur');
  });
});
