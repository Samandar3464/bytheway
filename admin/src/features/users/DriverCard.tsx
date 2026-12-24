import { Loaded } from '../../core/ui/Loaded';
import { ApplicationDetails } from '../drivers/ApplicationDetails';
import type { DriverApplication } from '../drivers/driverApplication';

export function DriverCard({ userId }: { userId: string }) {
  return (
    <section className="card">
      <h2>Haydovchi</h2>
      <Loaded<{ application: DriverApplication | null }>
        path={`/api/v1/admin/users/${userId}/driver-verification`}
        render={({ application }) =>
          application ? (
            <ApplicationDetails application={application} />
          ) : (
            <p className="muted">Haydovchilikka ariza bermagan.</p>
          )
        }
      />
    </section>
  );
}
