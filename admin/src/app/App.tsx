import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { useState } from 'react';
import { Navigate, Route, Routes } from 'react-router';
import { ApiError } from '../core/api/ApiError';
import { LoginPage } from '../features/auth/LoginPage';
import { AdministratorsPage } from '../features/administrators/AdministratorsPage';
import { BookingsPage } from '../features/bookings/BookingsPage';
import { ComplaintsPage } from '../features/complaints/ComplaintsPage';
import { DashboardPage } from '../features/dashboard/DashboardPage';
import { DriversPage } from '../features/drivers/DriversPage';
import { JournalPage } from '../features/journal/JournalPage';
import { RatingsPage } from '../features/ratings/RatingsPage';
import { RideRequestsPage } from '../features/rideRequests/RideRequestsPage';
import { SettingsPage } from '../features/settings/SettingsPage';
import { TripsPage } from '../features/trips/TripsPage';
import { UserPage } from '../features/users/UserPage';
import { UsersPage } from '../features/users/UsersPage';
import { AdminLayout } from './AdminLayout';

/** Faqat aloqa uzilishi va server xatosi bir marta qayta so'raladi, rad javobi emas. */
const isWorthRetrying = (failures: number, error: Error) =>
  failures < 1 && error instanceof ApiError && (error.status === 0 || error.status >= 500);

export function App() {
  const [queries] = useState(
    () => new QueryClient({ defaultOptions: { queries: { retry: isWorthRetrying } } }),
  );
  return (
    <QueryClientProvider client={queries}>
      <Routes>
        <Route path="/login" element={<LoginPage />} />
        <Route element={<AdminLayout />}>
          <Route path="/" element={<DashboardPage />} />
          <Route path="/drivers" element={<DriversPage />} />
          <Route path="/complaints" element={<ComplaintsPage />} />
          <Route path="/ratings" element={<RatingsPage />} />
          <Route path="/trips" element={<TripsPage />} />
          <Route path="/ride-requests" element={<RideRequestsPage />} />
          <Route path="/bookings" element={<BookingsPage />} />
          <Route path="/users" element={<UsersPage />} />
          <Route path="/users/:id" element={<UserPage />} />
          <Route path="/journal" element={<JournalPage />} />
          <Route path="/administrators" element={<AdministratorsPage />} />
          <Route path="/settings" element={<SettingsPage />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Route>
      </Routes>
    </QueryClientProvider>
  );
}
