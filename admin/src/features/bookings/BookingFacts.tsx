import { PlaceName } from '../../core/map/PlaceName';
import { Badge } from '../../core/ui/Badge';
import { Facts } from '../../core/ui/Facts';
import { formatTime } from '../../core/ui/format';
import { PersonLink } from '../../core/ui/PersonLink';
import { Price } from '../../core/ui/Price';
import { type Booking, BOOKING_STATUSES } from './booking';

export function BookingFacts({ booking }: { booking: Booking }) {
  return (
    <Facts
      items={{
        Holati: <Badge {...BOOKING_STATUSES[booking.status]} />,
        Haydovchi: <PersonLink person={booking.driver} />,
        "Yo'lovchi": <PersonLink person={booking.passenger} />,
        Qayerdan: <PlaceName point={booking.pickup} />,
        Qayerga: <PlaceName point={booking.dropoff} />,
        'Chiqish vaqti': formatTime(booking.pickupAt),
        'Necha kishi': booking.partySize,
        'Kishi boshiga narx': <Price soums={booking.pricePerPerson} />,
        Kelishilgan: formatTime(booking.createdAt),
      }}
    />
  );
}
