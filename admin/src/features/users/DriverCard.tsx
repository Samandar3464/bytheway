import { useQuery } from '@tanstack/react-query';
import { getJson } from '../../core/api/client';
import { ActionError } from '../../core/ui/ActionError';
import { ApplicationDetails } from '../drivers/ApplicationDetails';
import type { DriverApplication } from '../drivers/driverApplication';

export function DriverCard({ userId }: { userId: string }) {
  const path = `/api/v1/admin/users/${userId}/driver-verification`;
  const { data, isPending, error } = useQuery({
    queryKey: [path],
    queryFn: () => getJson<{ application: DriverApplication | null }>(path),
  });
  return (
    <section className="card">
      <h2>Haydovchi</h2>
      {isPending && <p className="muted">Yuklanmoqda…</p>}
      <ActionError error={error} />
      {data?.application && <ApplicationDetails application={data.application} />}
      {data && !data.application && <p className="muted">Haydovchilikka ariza bermagan.</p>}
    </section>
  );
}
