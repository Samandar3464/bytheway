--liquibase formatted sql

--changeset bytheway:004-offer-and-booking

create table offers (
    id                uuid primary key,
    trip_id           uuid             not null references trips (id),
    ride_request_id   uuid             not null references ride_requests (id),
    driver_id         uuid             not null references users (id),
    passenger_id      uuid             not null references users (id),
    proposed_by       text             not null check (proposed_by in ('DRIVER', 'PASSENGER')),
    price_per_person  bigint           not null check (price_per_person >= 0),
    party_size        integer          not null check (party_size between 1 and 8),
    segment_start     double precision not null,
    segment_end       double precision not null,
    pickup_at         timestamptz      not null,
    previous_offer_id uuid references offers (id),
    status            text             not null
        check (status in ('PENDING', 'ACCEPTED', 'REJECTED', 'COUNTERED', 'EXPIRED', 'CANCELLED')),
    expires_at        timestamptz      not null,
    created_at        timestamptz      not null,
    version           bigint           not null,
    check (driver_id <> passenger_id),
    check (0 <= segment_start and segment_start < segment_end and segment_end <= 1)
);

create unique index offers_one_pending_idx on offers (trip_id, ride_request_id) where status = 'PENDING';
create index offers_request_idx on offers (ride_request_id) where status = 'PENDING';
create index offers_expiry_idx on offers (expires_at) where status = 'PENDING';
create index offers_driver_idx on offers (driver_id, created_at desc);
create index offers_passenger_idx on offers (passenger_id, created_at desc);

create table bookings (
    id               uuid primary key,
    offer_id         uuid                   not null unique references offers (id),
    trip_id          uuid                   not null references trips (id),
    ride_request_id  uuid                   not null unique references ride_requests (id),
    driver_id        uuid                   not null references users (id),
    passenger_id     uuid                   not null references users (id),
    price_per_person bigint                 not null check (price_per_person >= 0),
    party_size       integer                not null check (party_size between 1 and 8),
    segment_start    double precision       not null,
    segment_end      double precision       not null,
    pickup_point     geography(Point, 4326) not null,
    dropoff_point    geography(Point, 4326) not null,
    pickup_at        timestamptz            not null,
    status           text                   not null
        check (status in ('ACCEPTED', 'PICKED_UP', 'COMPLETED', 'CANCELLED', 'NO_SHOW')),
    created_at       timestamptz            not null,
    version          bigint                 not null,
    check (driver_id <> passenger_id),
    check (0 <= segment_start and segment_start < segment_end and segment_end <= 1)
);

create index bookings_trip_idx on bookings (trip_id) where status in ('ACCEPTED', 'PICKED_UP');
create index bookings_driver_idx on bookings (driver_id, created_at desc);
create index bookings_passenger_idx on bookings (passenger_id, created_at desc);
