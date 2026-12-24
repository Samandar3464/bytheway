import { ApiError, type Problem } from './ApiError';
import { currentSession, keepSession, type Session } from './session';

type Method = 'GET' | 'POST';

async function send(method: Method, path: string, body?: object, token?: string) {
  const headers = new Headers();
  if (token) headers.set('Authorization', `Bearer ${token}`);
  if (body) headers.set('Content-Type', 'application/json');
  let response: Response;
  try {
    response = await fetch(path, { method, headers, body: body && JSON.stringify(body) });
  } catch {
    throw new ApiError(0, { detail: "Server bilan aloqa yo'q." });
  }
  if (response.ok) return response;
  // Proksi xatosi JSON bo'lmasligi mumkin, unda umumiy xabar chiqadi
  throw new ApiError(response.status, (await response.json().catch(() => ({}))) as Problem);
}

let renewal: Promise<Session> | null = null;

/** Refresh token bir martalik, shuning uchun parallel so'rovlar bitta yangilashni kutadi. */
function renew(refreshToken: string) {
  renewal ??= send('POST', '/api/v1/auth/refresh', { refreshToken })
    .then(async (response) => {
      const next = (await response.json()) as Session;
      // Kutish paytida chiqib ketilgan bo'lsa, sessiya qayta tiklanmaydi
      if (currentSession()?.refreshToken === refreshToken) keepSession(next);
      return next;
    })
    .finally(() => {
      renewal = null;
    });
  return renewal;
}

async function request(method: Method, path: string, body?: object) {
  const session = currentSession();
  if (!session) throw new ApiError(401, { detail: 'Qaytadan kiring.' });
  try {
    return await send(method, path, body, session.accessToken);
  } catch (error) {
    if (!(error instanceof ApiError) || error.status !== 401) throw error;
  }
  // Boshqa so'rov tokenni shu orada yangilagan bo'lishi mumkin
  const latest = currentSession();
  if (latest && latest.accessToken !== session.accessToken) {
    return send(method, path, body, latest.accessToken);
  }
  try {
    const renewed = await renew(session.refreshToken);
    return await send(method, path, body, renewed.accessToken);
  } catch (error) {
    if (error instanceof ApiError && error.status === 401) keepSession(null);
    throw error;
  }
}

export async function getJson<T>(path: string) {
  return (await (await request('GET', path)).json()) as T;
}

/** O'zgartirmaydigan so'rov: koordinata manzil qatoriga, u orqali logga tushmasligi uchun POST. */
export async function postForJson<T>(path: string, body: object) {
  return (await (await request('POST', path, body)).json()) as T;
}

export async function getBlob(path: string) {
  return (await request('GET', path)).blob();
}

export async function post(path: string, body: object = {}) {
  await request('POST', path, body);
}

/** `codeSent` bo'lmasa, odam avval botda raqamini tasdiqlaydi. */
export interface StartedLogin {
  id: string;
  botUrl: string;
  codeSent: boolean;
}

export async function startLogin(phone: string) {
  const response = await send('POST', '/api/v1/auth/login-requests', { phone });
  return (await response.json()) as StartedLogin;
}

export async function confirmLogin(id: string, code: string) {
  const response = await send('POST', `/api/v1/auth/login-requests/${id}/confirm`, { code });
  keepSession((await response.json()) as Session);
}

export async function signOut() {
  const session = currentSession();
  keepSession(null);
  if (session) {
    await send('POST', '/api/v1/auth/logout', { refreshToken: session.refreshToken });
  }
}
