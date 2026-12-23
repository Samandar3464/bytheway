import { screen } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { currentSession } from '../../core/api/session';
import { admin, fakeBackend, pageOf } from '../../test/fakeBackend';
import { openPanel } from '../../test/openPanel';

const APPLICATIONS = 'GET /api/v1/admin/driver-verifications';
const telegramClient = () => ({ body: { clientId: '42' } });

function telegramAnswers(result: { id_token?: string; error?: string }) {
  window.Telegram = { Login: { auth: (_options, callback) => callback(result) } };
}

describe('login', () => {
  it('opens the panel after Telegram confirms the administrator', async () => {
    telegramAnswers({ id_token: 'telegram-token' });
    const backend = fakeBackend({
      'GET /api/v1/auth/telegram': telegramClient,
      'POST /api/v1/auth/telegram': () => ({
        body: { accessToken: 'access-1', refreshToken: 'refresh-1' },
      }),
      'GET /api/v1/me': admin,
      [APPLICATIONS]: () => pageOf([]),
    });
    const user = openPanel('/users', { signedIn: false });

    await user.click(await screen.findByRole('button', { name: 'Telegram orqali kirish' }));

    expect(await screen.findByRole('heading', { name: 'Haydovchi arizalari' })).toBeVisible();
    expect(backend.sent.find((request) => request.method === 'POST')?.body).toEqual({
      idToken: 'telegram-token',
    });
  });

  it('stays quiet when the Telegram window is closed', async () => {
    telegramAnswers({ error: 'popup_closed' });
    fakeBackend({ 'GET /api/v1/auth/telegram': telegramClient });
    const user = openPanel('/login', { signedIn: false });

    await user.click(await screen.findByRole('button', { name: 'Telegram orqali kirish' }));

    expect(screen.queryByRole('alert')).not.toBeInTheDocument();
    expect(currentSession()).toBeNull();
  });

  it('keeps ordinary users out', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': () => ({ body: { name: 'Bobur', role: 'USER' } }),
    });
    openPanel('/drivers');

    expect(await screen.findByText('Bobur, bu hisob administrator emas.')).toBeVisible();
    expect(backend.sentTo('/api/v1/admin/driver-verifications')).toHaveLength(0);
  });

  it('closes the session on the server when signing out', async () => {
    const backend = fakeBackend({
      'GET /api/v1/auth/telegram': telegramClient,
      'GET /api/v1/me': admin,
      [APPLICATIONS]: () => pageOf([]),
      'POST /api/v1/auth/logout': () => ({ status: 204 }),
    });
    const user = openPanel('/drivers');

    await user.click(await screen.findByRole('button', { name: 'Chiqish' }));

    expect(await screen.findByRole('button', { name: 'Telegram orqali kirish' })).toBeVisible();
    expect(backend.sentTo('/api/v1/auth/logout')[0]?.body).toEqual({ refreshToken: 'refresh-1' });
  });
});
