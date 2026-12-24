import { screen } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { currentSession } from '../../core/api/session';
import { admin, fakeBackend, pageOf } from '../../test/fakeBackend';
import { openPanel } from '../../test/openPanel';

const APPLICATIONS = 'GET /api/v1/admin/driver-verifications';
const START = '/api/v1/auth/login-requests';
const CONFIRM = `${START}/l1/confirm`;
const BOT_URL = 'https://t.me/bytheway_bot?start=l1';
const started = (codeSent: boolean) => () => ({
  status: 201,
  body: { id: 'l1', botUrl: BOT_URL, codeSent },
});

async function enterPhoneAndCode(user: ReturnType<typeof openPanel>) {
  await user.type(screen.getByLabelText('Telefon raqami'), '90 000 00 01');
  await user.click(screen.getByRole('button', { name: 'Kod olish' }));
  await user.type(await screen.findByLabelText('Kod'), '123456');
  await user.click(screen.getByRole('button', { name: 'Kirish' }));
}

describe('login', () => {
  it('opens the panel after the administrator enters the code', async () => {
    const backend = fakeBackend({
      [`POST ${START}`]: started(true),
      [`POST ${CONFIRM}`]: () => ({
        body: { accessToken: 'access-1', refreshToken: 'refresh-1' },
      }),
      'GET /api/v1/me': admin,
      [APPLICATIONS]: () => pageOf([]),
    });
    const user = openPanel('/users', { signedIn: false });

    await enterPhoneAndCode(user);

    expect(await screen.findByRole('heading', { name: 'Haydovchi arizalari' })).toBeVisible();
    expect(screen.getByText('Aziza Karimova')).toBeVisible();
    expect(backend.sentTo(START)[0]?.body).toEqual({ phone: '+998900000001' });
    expect(backend.sentTo(CONFIRM)[0]?.body).toEqual({ code: '123456' });
  });

  it('sends an unknown phone to the bot first', async () => {
    fakeBackend({ [`POST ${START}`]: started(false) });
    const user = openPanel('/login', { signedIn: false });

    await user.type(screen.getByLabelText('Telefon raqami'), '+998 90 000-00-01');
    await user.click(screen.getByRole('button', { name: 'Kod olish' }));

    const link = await screen.findByRole('link', { name: 'Telegram botni ochish' });
    expect(link).toHaveAttribute('href', BOT_URL);
  });

  it('lets a wrong code be corrected', async () => {
    fakeBackend({
      [`POST ${START}`]: started(true),
      [`POST ${CONFIRM}`]: () => ({ status: 400, body: { code: 'LOGIN_CODE_INVALID' } }),
    });
    const user = openPanel('/login', { signedIn: false });

    await enterPhoneAndCode(user);

    expect(await screen.findByRole('alert')).toHaveTextContent("Kod noto'g'ri.");
    expect(screen.getByLabelText('Kod')).toHaveValue('123456');
    expect(currentSession()).toBeNull();
  });

  it('asks for the phone again when the code is too old', async () => {
    fakeBackend({
      [`POST ${START}`]: started(true),
      [`POST ${CONFIRM}`]: () => ({ status: 409, body: { code: 'LOGIN_REQUEST_EXPIRED' } }),
    });
    const user = openPanel('/login', { signedIn: false });

    await enterPhoneAndCode(user);

    expect(await screen.findByRole('alert')).toHaveTextContent('Kod eskirgan');
    await user.type(screen.getByLabelText('Telefon raqami'), '900000001');
    await user.click(screen.getByRole('button', { name: 'Kod olish' }));
    expect(await screen.findByLabelText('Kod')).toHaveValue('');
  });

  it('keeps ordinary users out', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': () => ({ body: { firstName: 'Bobur', lastName: null, role: 'USER' } }),
    });
    openPanel('/drivers');

    expect(await screen.findByText('Bobur, bu hisob administrator emas.')).toBeVisible();
    expect(backend.sentTo('/api/v1/admin/driver-verifications')).toHaveLength(0);
  });

  it('closes the session on the server when signing out', async () => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      [APPLICATIONS]: () => pageOf([]),
      'POST /api/v1/auth/logout': () => ({ status: 204 }),
    });
    const user = openPanel('/drivers');

    await user.click(await screen.findByRole('button', { name: 'Chiqish' }));

    expect(await screen.findByRole('button', { name: 'Kod olish' })).toBeVisible();
    expect(backend.sentTo('/api/v1/auth/logout')[0]?.body).toEqual({ refreshToken: 'refresh-1' });
  });
});
