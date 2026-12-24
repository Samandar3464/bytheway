import { screen, within } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { admin, fakeBackend, pageOf } from '../../test/fakeBackend';
import { openPanel } from '../../test/openPanel';

const LIST = '/api/v1/admin/complaints';
const complaint = {
  id: 'c1',
  reason: 'UNSAFE_DRIVING',
  comment: 'Juda tez haydadi',
  status: 'OPEN',
  createdAt: '2026-12-20T08:00:00Z',
  resolution: null,
  author: { id: 'u2', name: 'Dilnoza', phone: '+998902223344' },
  accused: { id: 'u1', name: 'Bobur', phone: '+998901112233' },
};

const openComplaint = async (user: ReturnType<typeof openPanel>) =>
  user.click(await screen.findByRole('button', { name: 'Xavfli haydadi' }));

describe('complaints', () => {
  it('blocks the accused, not the author', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: () => pageOf([complaint]),
      'POST /api/v1/admin/users/u1/block': () => ({ body: {} }),
    });
    const user = openPanel('/complaints');

    await openComplaint(user);
    await user.click(screen.getByRole('button', { name: 'Bloklash' }));
    const dialog = within(screen.getByRole('dialog', { name: 'Bobur: bloklash' }));
    await user.type(dialog.getByRole('textbox'), 'Xavfli haydash');
    await user.click(dialog.getByRole('button', { name: 'Bloklash' }));

    expect(await screen.findByText('Bobur bloklandi.')).toBeVisible();
    expect(backend.sentTo('/api/v1/admin/users/u1/block')[0]?.body).toEqual({
      reason: 'Xavfli haydash',
    });
  });

  it('explains that another administrator already resolved it', async () => {
    fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: () => pageOf([complaint]),
      [`POST ${LIST}/c1/resolve`]: () => ({ status: 409, body: { code: 'COMPLAINT_RESOLVED' } }),
    });
    const user = openPanel('/complaints');

    await openComplaint(user);
    await user.click(screen.getByRole('button', { name: 'Yopish' }));
    const dialog = within(screen.getByRole('dialog', { name: 'Shikoyatni yopish' }));
    await user.type(dialog.getByRole('textbox'), 'Ogohlantirildi');
    await user.click(dialog.getByRole('button', { name: 'Yopish' }));

    expect(await screen.findByRole('alert')).toHaveTextContent('Shikoyat allaqachon yopilgan.');
  });
});
