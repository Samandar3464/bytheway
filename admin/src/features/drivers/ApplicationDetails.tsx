import { ActionError } from '../../core/ui/ActionError';
import { Badge } from '../../core/ui/Badge';
import { CancelAction } from '../../core/ui/CancelAction';
import { Facts } from '../../core/ui/Facts';
import { formatPhone, formatTime } from '../../core/ui/format';
import { ReasonButton } from '../../core/ui/ReasonButton';
import { useAdminAction } from '../../core/ui/useAdminAction';
import { DocumentPhoto } from './DocumentPhoto';
import { type DriverApplication, STATUSES } from './driverApplication';

export function ApplicationDetails({ application }: { application: DriverApplication }) {
  const { verification, driver } = application;
  const { vehicle } = verification;
  const path = `/api/v1/admin/driver-verifications/${verification.id}`;
  const action = useAdminAction();

  return (
    <>
      <Facts
        items={{
          Holati: <Badge {...STATUSES[verification.status]} />,
          Telefon: <span className="mono">{formatPhone(driver.phone)}</span>,
          Mashina: `${vehicle.model}, ${vehicle.color}`,
          'Davlat raqami': <span className="mono">{vehicle.plate}</span>,
          "O'rinlar": vehicle.seats,
          Yuborilgan: formatTime(verification.submittedAt),
          Sababi: verification.rejectionReason,
        }}
      />
      <div className="documents">
        <DocumentPhoto title="Guvohnoma" path={`${path}/documents/DRIVER_LICENSE`} />
        <DocumentPhoto title="Texpasport" path={`${path}/documents/VEHICLE_REGISTRATION`} />
      </div>
      {verification.status === 'PENDING' && (
        <div className="actions end">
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
        </div>
      )}
      {verification.status === 'APPROVED' && (
        <CancelAction
          text="Ruxsatni qaytarib olish"
          title={`${driver.name}: haydovchi ruxsatini qaytarib olish`}
          label="Sababi, haydovchi uni ko'radi. Ochiq safarlari ham bekor bo'ladi"
          path={`${path}/revoke`}
        />
      )}
      <ActionError error={action.error} />
    </>
  );
}
