import { PlaceName } from '../../core/map/PlaceName';
import { Badge } from '../../core/ui/Badge';
import { CancelAction } from '../../core/ui/CancelAction';
import { Facts } from '../../core/ui/Facts';
import { formatTime } from '../../core/ui/format';
import { PersonLink } from '../../core/ui/PersonLink';
import { Price } from '../../core/ui/Price';
import { OfferHistory } from '../offers/OfferHistory';
import { REQUEST_STATUSES, type RideRequest } from './rideRequest';

export function RideRequestDetails({ rideRequest }: { rideRequest: RideRequest }) {
  const { request, passenger, createdAt } = rideRequest;
  return (
    <>
      <Facts
        items={{
          Holati: <Badge {...REQUEST_STATUSES[request.status]} />,
          "Yo'lovchi": <PersonLink person={passenger} />,
          Qayerdan: <PlaceName point={request.pickup} />,
          Qayerga: <PlaceName point={request.dropoff} />,
          'Necha kishi': request.partySize,
          'Kishi boshiga narx': <Price soums={request.pricePerPerson} />,
          "E'lon qilingan": formatTime(createdAt),
        }}
      />
      <h3>Narx takliflari</h3>
      <OfferHistory params={{ rideRequestId: request.id }} />
      {request.status === 'OPEN' && (
        <CancelAction
          text="E'lonni yopish"
          title={`${passenger.name}: e'lonni yopish`}
          label="Sababi. Yo'lovchiga xabar boradi, sabab jurnalda qoladi"
          path={`/api/v1/admin/ride-requests/${request.id}/cancel`}
        />
      )}
    </>
  );
}
