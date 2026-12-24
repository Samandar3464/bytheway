package uz.bytheway.offer.application;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.booking.BookingApi;
import uz.bytheway.booking.NewBooking;
import uz.bytheway.booking.SeatPlan;
import uz.bytheway.offer.OfferAccepted;
import uz.bytheway.offer.OfferClosed;
import uz.bytheway.offer.OfferReceived;
import uz.bytheway.offer.domain.Offer;
import uz.bytheway.offer.domain.OfferRepository;
import uz.bytheway.offer.domain.OfferStatus;
import uz.bytheway.offer.domain.OfferSubject;
import uz.bytheway.offer.domain.OfferTarget;
import uz.bytheway.riderequest.OpenRideRequest;
import uz.bytheway.riderequest.RideRequestApi;
import uz.bytheway.riderequest.RideRequestCancelled;
import uz.bytheway.riderequest.RideRequestMoved;
import uz.bytheway.shared.AppSettings;
import uz.bytheway.shared.AppSettings.Setting;
import uz.bytheway.trip.LockedTrip;
import uz.bytheway.trip.PassengerRoute;
import uz.bytheway.trip.TripApi;
import uz.bytheway.trip.TripCancelled;
import uz.bytheway.trip.TripCandidate;
import uz.bytheway.trip.TripCompleted;

/**
 * Narx kelishuvi. Qulflash tartibi hamma amalda bir xil: safar, yo'lovchi e'loni, keyin takliflar
 * ID bo'yicha.
 */
@Service
public class OfferService {

    private final OfferRepository offers;
    private final TripApi trips;
    private final RideRequestApi rideRequests;
    private final BookingApi bookings;
    private final AppSettings settings;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    OfferService(
            OfferRepository offers,
            TripApi trips,
            RideRequestApi rideRequests,
            BookingApi bookings,
            AppSettings settings,
            ApplicationEventPublisher events,
            Clock clock) {
        this.offers = offers;
        this.trips = trips;
        this.rideRequests = rideRequests;
        this.bookings = bookings;
        this.settings = settings;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    public UUID propose(UUID userId, UUID tripId, UUID requestId, long price) {
        LockedTrip trip = trips.lockOpen(tripId);
        OpenRideRequest request = rideRequests.lockOpen(requestId);
        if (!userId.equals(trip.driverId()) && !userId.equals(request.passengerId())) {
            throw OfferErrors.notParticipant();
        }
        Instant now = clock.instant();
        OfferSubject subject = subjectOf(trip, request, now);
        requireFreeSeats(trip, subject);
        closeOverdueOrFail(subject, now);
        Offer offer = Offer.propose(subject, userId, price, expiryOf(trip, request, now), now);
        return send(offer, userId);
    }

    @Transactional
    public UUID counter(UUID userId, UUID offerId, long price) {
        OfferTarget target = findTarget(offerId);
        LockedTrip trip = trips.lockOpen(target.tripId());
        OpenRideRequest request = rideRequests.lockOpen(target.rideRequestId());
        Instant now = clock.instant();
        Offer next = find(offerId).counter(userId, price, expiryOf(trip, request, now), now);
        // Bir juftlikda bitta ochiq taklif bo'ladi, avvalgisi bazada oldin yopilishi kerak
        offers.flush();
        return send(next, userId);
    }

    /**
     * Takroriy so'rov yangi kelishuv yaratmaydi, avvalgisini qaytaradi.
     *
     * @return kelishuv ID'si
     */
    @Transactional
    public UUID accept(UUID userId, UUID offerId) {
        OfferTarget target = findTarget(offerId);
        LockedTrip trip = trips.lockOpen(target.tripId());
        if (offers.isAccepted(offerId)) {
            find(offerId).requireRecipient(userId);
            return bookings.requireByOffer(offerId);
        }
        OpenRideRequest request = rideRequests.lockOpen(target.rideRequestId());
        List<Offer> pending =
                offers.lockPending(target.tripId(), target.rideRequestId(), request.passengerId());
        Offer offer = find(offerId);
        offer.accept(userId, clock.instant());
        OfferSubject subject = offer.subject();
        if (trip.hasPassed(subject.segment().start())) {
            throw OfferErrors.routeMismatch();
        }
        requireFreeSeats(trip, subject);
        UUID bookingId = bookings.book(agreementOf(offer, request));
        rideRequests.markMatched(request.id());
        pending.remove(offer);
        closeImpossible(pending, trip, request);
        events.publishEvent(new OfferAccepted(offerId, bookingId, offer.counterpartOf(userId)));
        return bookingId;
    }

    @Transactional
    public void reject(UUID userId, UUID offerId) {
        Offer offer = find(offerId);
        offer.reject(userId, clock.instant());
        announceClosed(offer);
    }

    @Transactional
    public void withdraw(UUID userId, UUID offerId) {
        Offer offer = find(offerId);
        offer.withdraw(userId, clock.instant());
        announceClosed(offer);
    }

    /** Safar bilan bir tranzaksiyada: yopilgan safarga taklif qolmasligi kerak. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void closeAll(TripCancelled event) {
        closeOffersOf(event.tripId());
    }

    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void closeAll(TripCompleted event) {
        closeOffersOf(event.tripId());
    }

    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void closeAll(RideRequestCancelled event) {
        closeOffersOfRequest(event.requestId());
    }

    /** Taklifdagi narx, chiqish vaqti va yo'l bo'lagi eski joyga tegishli. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void closeAll(RideRequestMoved event) {
        closeOffersOfRequest(event.requestId());
    }

    /**
     * Yo'lovchi band bo'ldi: shu e'lonning takliflari va uning boshqa haydovchilarga yuborgan
     * so'rovlari yopiladi. Haydovchining esa qolgan o'rniga sig'maydigan takliflari yopiladi.
     */
    private void closeImpossible(List<Offer> pending, LockedTrip trip, OpenRideRequest matched) {
        SeatPlan plan = seatPlanOf(trip);
        for (Offer offer : pending) {
            OfferSubject subject = offer.subject();
            boolean sameTrip = subject.tripId().equals(trip.id());
            if (subject.rideRequestId().equals(matched.id())
                    || offer.isSentByPassenger(matched.passengerId())
                    || (sameTrip && !fits(plan, trip, subject))) {
                close(offer);
            }
        }
    }

    private void closeOffersOf(UUID tripId) {
        offers.findByTripIdAndStatusOrderById(tripId, OfferStatus.PENDING).forEach(this::close);
    }

    private void closeOffersOfRequest(UUID requestId) {
        offers.findByRideRequestIdAndStatusOrderById(requestId, OfferStatus.PENDING)
                .forEach(this::close);
    }

    private UUID send(Offer offer, UUID proposerId) {
        offers.save(offer);
        events.publishEvent(new OfferReceived(offer.id(), offer.counterpartOf(proposerId)));
        return offer.id();
    }

    private void close(Offer offer) {
        offer.close();
        announceClosed(offer);
    }

    private void announceClosed(Offer offer) {
        OfferSubject subject = offer.subject();
        events.publishEvent(new OfferClosed(offer.id(), subject.driverId(), subject.passengerId()));
    }

    private OfferSubject subjectOf(LockedTrip trip, OpenRideRequest request, Instant now) {
        PassengerRoute route =
                new PassengerRoute(
                        request.passengerId(),
                        request.pickup(),
                        request.dropoff(),
                        now.isAfter(request.windowStart()) ? now : request.windowStart(),
                        request.windowEnd(),
                        request.partySize());
        TripCandidate match =
                trips.findPassingBy(trip.id(), route).orElseThrow(OfferErrors::routeMismatch);
        return new OfferSubject(
                trip.id(),
                request.id(),
                trip.driverId(),
                request.passengerId(),
                request.partySize(),
                match.segment(),
                match.pickupAt());
    }

    /**
     * Muddati o'tgan taklif hali bazada ochiq turgan bo'lishi mumkin, u yangisiga xalaqit bermaydi.
     */
    private void closeOverdueOrFail(OfferSubject subject, Instant now) {
        offers.findByTripIdAndRideRequestIdAndStatus(
                        subject.tripId(), subject.rideRequestId(), OfferStatus.PENDING)
                .ifPresent(existing -> {
                    if (existing.statusAt(now) == OfferStatus.PENDING) {
                        throw OfferErrors.alreadyPending();
                    }
                    existing.expire();
                    offers.flush();
                });
    }

    private void requireFreeSeats(LockedTrip trip, OfferSubject subject) {
        if (!fits(seatPlanOf(trip), trip, subject)) {
            throw OfferErrors.noFreeSeats();
        }
    }

    private SeatPlan seatPlanOf(LockedTrip trip) {
        return bookings.seatPlans(List.of(trip.id())).get(trip.id());
    }

    private static boolean fits(SeatPlan plan, LockedTrip trip, OfferSubject subject) {
        return plan.occupiedWithin(subject.segment()) + subject.partySize() <= trip.seats();
    }

    private Instant expiryOf(LockedTrip trip, OpenRideRequest request, Instant now) {
        Duration ttl =
                settings.minutes(
                        trip.onTheWay()
                                ? Setting.OFFER_ACTIVE_TRIP_MINUTES
                                : Setting.OFFER_PLANNED_TRIP_MINUTES);
        Instant expiry = now.plus(ttl);
        return expiry.isBefore(request.windowEnd()) ? expiry : request.windowEnd();
    }

    private static NewBooking agreementOf(Offer offer, OpenRideRequest request) {
        OfferSubject subject = offer.subject();
        return new NewBooking(
                offer.id(),
                subject.tripId(),
                subject.rideRequestId(),
                subject.driverId(),
                subject.passengerId(),
                offer.pricePerPerson(),
                subject.partySize(),
                subject.segment(),
                request.pickup(),
                request.dropoff(),
                subject.pickupAt());
    }

    private OfferTarget findTarget(UUID offerId) {
        return offers.findTarget(offerId).orElseThrow(OfferErrors::notFound);
    }

    private Offer find(UUID offerId) {
        return offers.lock(offerId).orElseThrow(OfferErrors::notFound);
    }
}
