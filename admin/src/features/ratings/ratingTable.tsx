import { Facts } from '../../core/ui/Facts';
import { formatTime } from '../../core/ui/format';
import { Loaded } from '../../core/ui/Loaded';
import type { Column } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import type { Booking } from '../bookings/booking';
import { BookingFacts } from '../bookings/BookingFacts';
import type { Rating } from './rating';

function Score({ score }: { score: number }) {
  return (
    <>
      <span className="star">★</span> {score}
    </>
  );
}

/** Odamning o'z sahifasida uning ismi takrorlanmaydi. */
export const RECEIVED_COLUMNS: Column<Rating>[] = [
  { title: 'Kim baholagan', render: ({ author }) => <PersonLabel person={author} /> },
  { title: 'Baho', render: ({ score }) => <Score score={score} /> },
  { title: 'Izoh', render: ({ comment }) => comment },
  { title: 'Vaqti', render: ({ createdAt }) => formatTime(createdAt) },
];

export const RATING_COLUMNS: Column<Rating>[] = [
  { title: 'Kim baholangan', render: ({ rated }) => <PersonLabel person={rated} /> },
  ...RECEIVED_COLUMNS,
];

export const ratingTable = {
  idOf: ({ bookingId, author }: Rating) => `${bookingId}-${author.id}`,
  details: {
    titleOf: ({ rated, score }: Rating) => `${rated.name}: ${score} ball`,
    render: ({ bookingId, score, comment }: Rating) => (
      <>
        <Facts items={{ Baho: <Score score={score} />, Izoh: comment }} />
        <h3>Qaysi kelishuv haqida</h3>
        <Loaded<Booking>
          path={`/api/v1/admin/bookings/${bookingId}`}
          render={(booking) => <BookingFacts booking={booking} />}
        />
      </>
    ),
  },
};
