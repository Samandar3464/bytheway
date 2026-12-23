--liquibase formatted sql

--changeset bytheway:003-trip-and-ride-request
--comment: Flyway davrida yaratilgan bazada jadvallar bor, ular qayta yaratilmaydi
--preconditions onFail:MARK_RAN
--precondition-sql-check expectedResult:0 select count(*) from information_schema.tables where table_schema = current_schema() and table_name = 'trips'

create extension if not exists postgis;

create table saved_routes (
    id               uuid primary key,
    driver_id        uuid                   not null references users (id),
    name             text                   not null check (length(name) between 1 and 60),
    start_point      geography(Point, 4326) not null,
    end_point        geography(Point, 4326) not null,
    radius_m         integer                not null check (radius_m > 0),
    price_per_person bigint                 not null check (price_per_person >= 0),
    created_at       timestamptz            not null
);

create index saved_routes_driver_idx on saved_routes (driver_id, created_at desc);

create table trips (
    id               uuid primary key,
    driver_id        uuid                        not null references users (id),
    vehicle_id       uuid                        not null references vehicles (id),
    start_point      geography(Point, 4326)      not null,
    end_point        geography(Point, 4326)      not null,
    route            geography(LineString, 4326) not null,
    distance_m       integer                     not null check (distance_m > 0),
    duration_s       integer                     not null check (duration_s > 0),
    departs_at       timestamptz                 not null,
    seats            integer                     not null check (seats between 1 and 8),
    radius_m         integer                     not null check (radius_m > 0),
    price_per_person bigint                      not null check (price_per_person >= 0),
    status           text                        not null
        check (status in ('PLANNED', 'ACTIVE', 'COMPLETED', 'CANCELLED')),
    created_at       timestamptz                 not null,
    version          bigint                      not null
);

create index trips_driver_idx on trips (driver_id, departs_at desc);
create index trips_departure_idx on trips (departs_at) where status = 'PLANNED';
create index trips_route_idx on trips using gist (route) where status = 'PLANNED';

create table ride_requests (
    id               uuid primary key,
    passenger_id     uuid                   not null references users (id),
    pickup_point     geography(Point, 4326) not null,
    dropoff_point    geography(Point, 4326) not null,
    departs_at       timestamptz            not null,
    window_start     timestamptz            not null,
    window_end       timestamptz            not null,
    party_size       integer                not null check (party_size between 1 and 8),
    price_per_person bigint                 not null check (price_per_person >= 0),
    status           text                   not null
        check (status in ('OPEN', 'MATCHED', 'EXPIRED', 'CANCELLED')),
    created_at       timestamptz            not null,
    version          bigint                 not null,
    check (window_start <= departs_at and departs_at <= window_end)
);

create index ride_requests_passenger_idx on ride_requests (passenger_id, created_at desc);
create index ride_requests_expiry_idx on ride_requests (window_end) where status = 'OPEN';
create index ride_requests_pickup_idx on ride_requests using gist (pickup_point) where status = 'OPEN';
create index ride_requests_dropoff_idx on ride_requests using gist (dropoff_point) where status = 'OPEN';
