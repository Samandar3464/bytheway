import { describe, expect, it } from 'vitest';
import { fakeBackend } from '../../test/fakeBackend';
import { getJson } from './client';
import { currentSession, keepSession } from './session';

const expired = { accessToken: 'old', refreshToken: 'refresh-1' };
const renewed = { accessToken: 'new', refreshToken: 'refresh-2' };
const onlyNewToken = ({ token }: { token: string | null }) =>
  token === 'Bearer new' ? { body: 'ok' } : { status: 401, body: {} };

describe('client', () => {
  it('renews an expired token once for parallel requests', async () => {
    keepSession(expired);
    const backend = fakeBackend({
      'GET /a': onlyNewToken,
      'GET /b': onlyNewToken,
      'POST /api/v1/auth/refresh': () => ({ body: renewed }),
    });

    await expect(Promise.all([getJson('/a'), getJson('/b')])).resolves.toEqual(['ok', 'ok']);

    expect(backend.sentTo('/api/v1/auth/refresh')).toHaveLength(1);
    expect(currentSession()).toEqual(renewed);
  });

  it('ends the session when the refresh token is rejected', async () => {
    keepSession(expired);
    fakeBackend({
      'GET /a': onlyNewToken,
      'POST /api/v1/auth/refresh': () => ({ status: 401, body: {} }),
    });

    await expect(getJson('/a')).rejects.toThrow();

    expect(currentSession()).toBeNull();
  });

  it('keeps the session when the server is only unavailable', async () => {
    keepSession(expired);
    fakeBackend({
      'GET /a': onlyNewToken,
      'POST /api/v1/auth/refresh': () => ({ status: 503, body: {} }),
    });

    await expect(getJson('/a')).rejects.toThrow();

    expect(currentSession()).toEqual(expired);
  });
});
