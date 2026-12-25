import { screen, waitFor, within } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { admin, fakeBackend, pageOf } from '../../test/fakeBackend';
import { openPanel } from '../../test/openPanel';

const driver = { id: 'u1', name: 'Jasur', phone: '+998901112233' };
const passenger = { id: 'u2', name: 'Madina', phone: '+998902223344' };
const from = { lat: 41.3, lon: 69.25 };
const to = { lat: 41.31, lon: 69.28 };
const at = '2026-12-20T08:00:00Z';

const trip = {
  trip: {
    id: 't1',
    status: 'PLANNED',
    start: from,
    end: to,
    departAt: at,
    seats: 3,
    radiusKm: 1.5,
    pricePerPerson: 15000,
    distanceMeters: 8400,
  },
  driver,
  vehicle: { model: 'Cobalt', color: 'oq', plate: '01A123BC' },
  createdAt: at,
};
const rideRequest = {
  request: {
    id: 'r1',
    status: 'MATCHED',
    pickup: from,
    dropoff: to,
    departAt: at,
    partySize: 2,
    pricePerPerson: 10000,
  },
  passenger,
  createdAt: at,
};
const booking = {
  id: 'b1',
  status: 'ACCEPTED',
  tripId: 't1',
  rideRequestId: 'r1',
  driver,
  passenger,
  pricePerPerson: 12000,
  partySize: 2,
  pickup: from,
  dropoff: to,
  pickupAt: at,
  createdAt: at,
};
const offer = {
  id: 'o1',
  status: 'ACCEPTED',
  driver,
  passenger,
  proposedBy: 'PASSENGER',
  pricePerPerson: 12000,
  createdAt: at,
};

const backendWithRide = () =>
  fakeBackend({
    'GET /api/v1/me': admin,
    'GET /api/v1/admin/trips': () => pageOf([trip]),
    'GET /api/v1/admin/ride-requests': () => pageOf([rideRequest]),
    'GET /api/v1/admin/bookings': () => pageOf([booking]),
    'GET /api/v1/admin/offers': () => pageOf([offer]),
    'POST /api/v1/place-names': ({ body }) => ({
      body: { name: (body as typeof from).lat === from.lat ? 'Navoiy' : null, complete: true },
    }),
  });

describe('oversight', () => {
  it('opens a trip with its passengers, offers and place names', async () => {
    const backend = backendWithRide();
    const user = openPanel('/trips');

    await user.click(await screen.findByRole('button', { name: /Jasur/ }));
    const details = within(screen.getByRole('dialog', { name: /^Safar/ }));

    expect(await details.findByText('Navoiy')).toBeVisible();
    expect(await details.findByText('Xaritada belgilangan joy')).toBeVisible();
    expect(details.queryByText(/41\.3/)).not.toBeInTheDocument();
    expect(await details.findByRole('link', { name: /Madina/ })).toHaveAttribute(
      'href',
      '/users/u2',
    );
    expect(await details.findByText("Madina (yo'lovchi)")).toBeVisible();
    expect(backend.sentTo('/api/v1/admin/bookings')[0]?.query.get('tripId')).toBe('t1');
    expect(backend.sentTo('/api/v1/admin/offers')[0]?.query.get('tripId')).toBe('t1');
  });

  it('filters trips by status and can show all again', async () => {
    const backend = backendWithRide();
    const user = openPanel('/trips');

    await user.click(await screen.findByRole('button', { name: "Yo'lda" }));
    await user.click(screen.getByRole('button', { name: 'Hammasi' }));

    const statuses = backend
      .sentTo('/api/v1/admin/trips')
      .map(({ query }) => query.get('status') ?? '');
    expect(statuses.slice(0, 2)).toEqual(['', 'ACTIVE']);
    expect(screen.getByRole('button', { name: 'Hammasi' })).toHaveAttribute('aria-pressed', 'true');
  });

  it('shows offers made on a ride request', async () => {
    const backend = backendWithRide();
    const user = openPanel('/ride-requests');

    await user.click(await screen.findByRole('button', { name: /Madina/ }));

    expect(await screen.findByText('Qabul qilingan')).toBeVisible();
    expect(backend.sentTo('/api/v1/admin/offers')[0]?.query.get('rideRequestId')).toBe('r1');
  });

  it('shows how the price of an agreement was reached', async () => {
    const backend = backendWithRide();
    const user = openPanel('/bookings');

    await user.click(await screen.findByRole('button', { name: /Jasur/ }));

    expect(await screen.findByText("Madina (yo'lovchi)")).toBeVisible();
    const asked = backend.sentTo('/api/v1/admin/offers')[0]?.query;
    expect(asked?.get('tripId')).toBe('t1');
    expect(asked?.get('rideRequestId')).toBe('r1');
  });

  it.each([
    ['/trips', /Jasur/, 'Safarni bekor qilish', '/api/v1/admin/trips/t1/cancel'],
    ['/bookings', /Jasur/, 'Kelishuvni bekor qilish', '/api/v1/admin/bookings/b1/cancel'],
  ])('cancels from %s only with a reason', async (address, row, text, path) => {
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      'GET /api/v1/admin/trips': () => pageOf([trip]),
      'GET /api/v1/admin/bookings': () => pageOf([booking]),
      'GET /api/v1/admin/offers': () => pageOf([]),
      [`POST ${path}`]: () => ({ status: 409, body: { detail: "Mashinada yo'lovchi bor" } }),
    });
    const user = openPanel(address);

    await user.click((await screen.findAllByRole('button', { name: row }))[0] as HTMLElement);
    await user.click(await screen.findByRole('button', { name: text }));
    const dialog = within(screen.getByRole('dialog', { name: new RegExp(`${text}$`, 'i') }));
    expect(dialog.getByRole('button', { name: text })).toBeDisabled();
    await user.type(dialog.getByRole('textbox'), 'Shubhali');
    await user.click(dialog.getByRole('button', { name: text }));

    expect(await screen.findByText("Mashinada yo'lovchi bor")).toBeVisible();
    expect(backend.sentTo(path)[0]?.body).toEqual({ reason: 'Shubhali' });
  });

  it('offers to close only an open ride request', async () => {
    const open = { ...rideRequest, request: { ...rideRequest.request, status: 'OPEN' } };
    let shown = rideRequest;
    const backend = fakeBackend({
      'GET /api/v1/me': admin,
      'GET /api/v1/admin/ride-requests': () => pageOf([shown]),
      'GET /api/v1/admin/offers': () => pageOf([]),
      'POST /api/v1/admin/ride-requests/r1/cancel': () => {
        shown = rideRequest;
        return { body: {} };
      },
    });
    shown = open;
    const user = openPanel('/ride-requests');

    await user.click(await screen.findByRole('button', { name: /Madina/ }));
    await user.click(await screen.findByRole('button', { name: "E'lonni yopish" }));
    await user.type(screen.getByRole('textbox', { name: /Sababi/ }), 'Takroriy');
    await user.click(
      within(screen.getByRole('dialog', { name: /^Madina/ })).getByRole('button', {
        name: "E'lonni yopish",
      }),
    );

    await waitFor(() =>
      expect(screen.queryByRole('button', { name: "E'lonni yopish" })).not.toBeInTheDocument(),
    );
    expect(backend.sentTo('/api/v1/admin/ride-requests/r1/cancel')).toHaveLength(1);
  });
});
