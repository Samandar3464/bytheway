import { screen, within } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { admin, fakeBackend, pageOf } from '../../test/fakeBackend';
import { openPanel } from '../../test/openPanel';

const LIST = '/api/v1/admin/driver-verifications';

const application = (status = 'PENDING') => ({
  verification: {
    id: 'v1',
    status,
    vehicle: { model: 'Cobalt', plate: '01A123BC', color: 'oq', seats: 4 },
    submittedAt: '2026-12-20T08:00:00Z',
    rejectionReason: null,
  },
  driver: { id: 'u1', name: 'Bobur', phone: '+998901112233' },
});

describe('driver applications', () => {
  it('approves an application and reloads the list', async () => {
    let waiting = [application()];
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: () => pageOf(waiting),
      [`POST ${LIST}/v1/approve`]: () => {
        waiting = [];
        return { body: {} };
      },
    });
    const user = openPanel('/drivers');

    await user.click(await screen.findByRole('button', { name: 'Tasdiqlash' }));

    expect(await screen.findByText("Bunday ariza yo'q.")).toBeVisible();
    expect(backend.sentTo(`${LIST}/v1/approve`)).toHaveLength(1);
  });

  it('rejects only with a reason', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: () => pageOf([application()]),
      [`POST ${LIST}/v1/reject`]: () => ({ body: {} }),
    });
    const user = openPanel('/drivers');

    await user.click(await screen.findByRole('button', { name: 'Rad etish' }));
    const dialog = within(screen.getByRole('dialog'));
    expect(dialog.getByRole('button', { name: 'Rad etish' })).toBeDisabled();
    await user.type(dialog.getByRole('textbox'), '  Rasm xira ');
    await user.click(dialog.getByRole('button', { name: 'Rad etish' }));

    expect(backend.sentTo(`${LIST}/v1/reject`)[0]?.body).toEqual({ reason: 'Rasm xira' });
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  });

  it('offers no decision on a reviewed application', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: () => pageOf([application('APPROVED')]),
    });
    const user = openPanel('/drivers');

    await user.click(await screen.findByRole('button', { name: 'Tasdiqlangan' }));

    expect(await screen.findByText('Bobur, +998901112233')).toBeVisible();
    expect(screen.queryByRole('button', { name: 'Tasdiqlash' })).not.toBeInTheDocument();
    expect(backend.sentTo(LIST).at(-1)?.query.get('status')).toBe('APPROVED');
  });

  it('shows the error and retries on request', async () => {
    let isBroken = true;
    fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: () =>
        isBroken ? { status: 400, body: { detail: 'Xato so‘rov' } } : pageOf([application()]),
    });
    const user = openPanel('/drivers');

    expect(await screen.findByRole('alert')).toHaveTextContent('Xato so‘rov');
    isBroken = false;
    await user.click(screen.getByRole('button', { name: 'Qayta urinish' }));

    expect(await screen.findByText('Bobur, +998901112233')).toBeVisible();
  });

  it('steps back when the last page becomes empty', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      [`GET ${LIST}`]: ({ query }) =>
        query.get('page') === '0'
          ? pageOf([application()], { total: 20 })
          : pageOf([], { page: 1, total: 20 }),
    });
    openPanel('/drivers?page=2');

    expect(await screen.findByText('Bobur, +998901112233')).toBeVisible();
    expect(backend.sentTo(LIST).map(({ query }) => query.get('page'))).toEqual(['1', '0']);
  });
});
