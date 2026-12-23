import { render } from '@testing-library/react';
import { userEvent } from '@testing-library/user-event';
import { MemoryRouter } from 'react-router';
import { App } from '../app/App';
import { keepSession } from '../core/api/session';

export function openPanel(address: string, { signedIn = true } = {}) {
  if (signedIn) keepSession({ accessToken: 'access-1', refreshToken: 'refresh-1' });
  render(
    <MemoryRouter initialEntries={[address]}>
      <App />
    </MemoryRouter>,
  );
  return userEvent.setup();
}
