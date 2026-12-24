import '@testing-library/jest-dom/vitest';
import { cleanup } from '@testing-library/react';
import { afterEach } from 'vitest';
import { keepSession } from '../core/api/session';

// jsdom dialog oynasini ochib-yopishni bilmaydi
Object.assign(HTMLDialogElement.prototype, {
  showModal(this: HTMLDialogElement) {
    this.open = true;
  },
  close(this: HTMLDialogElement) {
    this.open = false;
  },
});

// jsdom Blob uchun havola bermaydi
Object.assign(URL, { createObjectURL: () => 'blob:photo', revokeObjectURL: () => undefined });

afterEach(() => {
  cleanup();
  keepSession(null);
});
