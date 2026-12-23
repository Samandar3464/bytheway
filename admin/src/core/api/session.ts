import { useSyncExternalStore } from 'react';

export interface Session {
  accessToken: string;
  refreshToken: string;
}

const STORAGE_KEY = 'bytheway-admin-session';
const listeners = new Set<() => void>();

/** Oyna yopilganda o'chsin deb sessionStorage: panel umumiy kompyuterda ham ochilishi mumkin. */
let session = JSON.parse(sessionStorage.getItem(STORAGE_KEY) ?? 'null') as Session | null;

export const currentSession = () => session;

export function keepSession(next: Session | null) {
  session = next;
  if (next) {
    sessionStorage.setItem(STORAGE_KEY, JSON.stringify(next));
  } else {
    sessionStorage.removeItem(STORAGE_KEY);
  }
  listeners.forEach((listener) => listener());
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

export const useSession = () => useSyncExternalStore(subscribe, currentSession);
