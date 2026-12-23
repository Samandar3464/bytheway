import { ActionError } from '../../core/ui/ActionError';
import { describePerson, formatTime } from '../../core/ui/format';
import { ReasonButton } from '../../core/ui/ReasonButton';
import { useAdminAction } from '../../core/ui/useAdminAction';
import { DocumentButton } from './DocumentButton';
import type { DriverApplication } from './driverApplication';

export function ApplicationCard({ application }: { application: DriverApplication }) {
  const { verification, driver } = application;
  const { vehicle } = verification;
  const path = `/api/v1/admin/driver-verifications/${verification.id}`;
  const action = useAdminAction();

  return (
    <article className="card">
      <h2>{describePerson(driver)}</h2>
      <p>
        {vehicle.model}, {vehicle.color}, {vehicle.plate}, {vehicle.seats} o'rin
      </p>
      <p className="muted">Yuborilgan: {formatTime(verification.submittedAt)}</p>
      {verification.rejectionReason && <p>Rad etish sababi: {verification.rejectionReason}</p>}
      <div className="actions">
        <DocumentButton text="Guvohnoma" path={`${path}/documents/DRIVER_LICENSE`} />
        <DocumentButton text="Texpasport" path={`${path}/documents/VEHICLE_REGISTRATION`} />
        {verification.status === 'PENDING' && (
          <>
            <ReasonButton
              text="Rad etish"
              title={`${driver.name}: arizani rad etish`}
              label="Sababi, haydovchi uni ko'radi"
              className="danger"
              disabled={action.isPending}
              onSubmit={(reason) => action.mutate({ path: `${path}/reject`, body: { reason } })}
            />
            <button
              className="primary"
              disabled={action.isPending}
              onClick={() => action.mutate({ path: `${path}/approve` })}
            >
              Tasdiqlash
            </button>
          </>
        )}
      </div>
      <ActionError error={action.error} />
    </article>
  );
}
