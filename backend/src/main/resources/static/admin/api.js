const SESSION_KEY = 'bytheway-admin-session';

const MESSAGES = {
  USER_BLOCKED: 'Bu hisob bloklangan.',
  ACCESS_DENIED: 'Bu hisob administrator emas.',
  ADMIN_CANNOT_BE_BLOCKED: "Administratorni bloklab bo'lmaydi.",
  USER_ALREADY_BLOCKED: 'Foydalanuvchi allaqachon bloklangan.',
  COMPLAINT_RESOLVED: 'Shikoyat allaqachon yopilgan.',
  CONCURRENT_CHANGE: "Ma'lumot o'zgargan, qayta urinib ko'ring.",
};

export class ApiError extends Error {
  constructor(status, problem) {
    super(MESSAGES[problem.code] ?? problem.detail ?? "Amal bajarilmadi, qayta urinib ko'ring.");
    this.status = status;
  }
}

let session = JSON.parse(sessionStorage.getItem(SESSION_KEY));
let renewal = null;
let onSessionEnd = () => {};

export const isSignedIn = () => session !== null;
export const whenSessionEnds = (listener) => { onSessionEnd = listener; };

function keep(next) {
  session = next;
  if (next) {
    sessionStorage.setItem(SESSION_KEY, JSON.stringify(next));
  } else {
    sessionStorage.removeItem(SESSION_KEY);
  }
}

async function send(method, path, body, token) {
  const headers = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  if (body) headers['Content-Type'] = 'application/json';
  let response;
  try {
    response = await fetch(path, { method, headers, body: body && JSON.stringify(body) });
  } catch {
    throw new ApiError(0, { detail: "Server bilan aloqa yo'q." });
  }
  if (response.ok) return response;
  throw new ApiError(response.status, await response.json().catch(() => ({})));
}

/** Refresh token bir martalik, shuning uchun parallel so'rovlar bitta yangilashni kutadi. */
function renew() {
  renewal ??= send('POST', '/api/v1/auth/refresh', { refreshToken: session.refreshToken })
    .then(async (response) => keep(await response.json()))
    .finally(() => { renewal = null; });
  return renewal;
}

async function request(method, path, body) {
  try {
    return await send(method, path, body, session.accessToken);
  } catch (error) {
    if (error.status !== 401) throw error;
  }
  try {
    await renew();
  } catch (error) {
    if (error.status === 401 || error.status === 403) {
      keep(null);
      onSessionEnd();
    }
    throw error;
  }
  return send(method, path, body, session.accessToken);
}

export const getJson = async (path) => (await request('GET', path)).json();
export const getBlob = async (path) => (await request('GET', path)).blob();
export const post = (path, body = {}) => request('POST', path, body);

export async function telegramClientId() {
  const client = await (await send('GET', '/api/v1/auth/telegram')).json();
  return Number(client.clientId);
}

export async function signIn(idToken) {
  keep(await (await send('POST', '/api/v1/auth/telegram', { idToken })).json());
}

export async function signOut() {
  const { refreshToken } = session;
  keep(null);
  await send('POST', '/api/v1/auth/logout', { refreshToken });
}
