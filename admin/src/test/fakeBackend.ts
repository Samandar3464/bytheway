import { vi } from 'vitest';

export interface SentRequest {
  method: string;
  path: string;
  query: URLSearchParams;
  body: unknown;
  token: string | null;
}

type Answer = { status?: number; body?: unknown };
type Handler = (request: SentRequest) => Answer;

/** `fetch` o'rnida turadi: javoblar "METHOD /yo'l" bo'yicha beriladi, so'rovlar yozib boriladi. */
export function fakeBackend(handlers: Record<string, Handler>) {
  const sent: SentRequest[] = [];
  vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
    const url = new URL(input as string, 'http://panel');
    const method = init?.method ?? 'GET';
    const request: SentRequest = {
      method,
      path: url.pathname,
      query: url.searchParams,
      body: init?.body ? (JSON.parse(init.body as string) as unknown) : undefined,
      token: new Headers(init?.headers).get('Authorization'),
    };
    sent.push(request);
    const handler = handlers[`${method} ${url.pathname}`];
    const { status = 200, body } = handler?.(request) ?? { status: 404, body: {} };
    return Promise.resolve(
      new Response(body === undefined ? null : JSON.stringify(body), { status }),
    );
  });
  return {
    sent,
    sentTo: (path: string) => sent.filter((request) => request.path === path),
    /** Menyudagi son uchun ketgan so'rovlarsiz. */
    listed: (path: string) =>
      sent.filter((request) => request.path === path && !request.query.has('size')),
  };
}

export const pageOf = (items: unknown[], { page = 0, size = 20, total = items.length } = {}) => ({
  body: { items, page, size, total },
});

export const admin = () => ({ body: { firstName: 'Aziza', lastName: 'Karimova', role: 'ADMIN' } });

export const moderator = () => ({
  body: { firstName: 'Bahrom', lastName: 'Umarov', role: 'MODERATOR' },
});
