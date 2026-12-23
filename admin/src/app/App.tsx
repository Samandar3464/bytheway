import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { useState } from 'react';
import { Navigate, Route, Routes } from 'react-router';
import { ApiError } from '../core/api/ApiError';
import { LoginPage } from '../features/auth/LoginPage';
import { ComplaintsPage } from '../features/complaints/ComplaintsPage';
import { DriversPage } from '../features/drivers/DriversPage';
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
        {/* Telegram kirish sahifasining aynan shu manzilini ro'yxatdan tekshiradi */}
        <Route path="/login" element={<LoginPage />} />
        <Route element={<AdminLayout />}>
          <Route path="/drivers" element={<DriversPage />} />
          <Route path="/complaints" element={<ComplaintsPage />} />
          <Route path="/users" element={<UsersPage />} />
          <Route path="*" element={<Navigate to="/drivers" replace />} />
        </Route>
      </Routes>
    </QueryClientProvider>
  );
}
