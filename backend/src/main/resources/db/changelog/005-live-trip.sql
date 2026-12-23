--liquibase formatted sql

--changeset bytheway:005-live-trip

-- Koordinata saqlanmaydi, faqat marshrutning qancha qismi o'tilgani. Safar yopilganda qator o'chadi
create table trip_positions (
    trip_id        uuid primary key references trips (id),
    route_position double precision not null check (route_position between 0 and 1),
    updated_at     timestamptz      not null
);

create unique index trips_one_active_idx on trips (driver_id) where status = 'ACTIVE';

-- Yo'ldagi safarlar ham qidiriladi, eski indekslar faqat rejalangan safarlarni bilardi
drop index trips_departure_idx;
drop index trips_route_idx;
create index trips_departure_idx on trips (departs_at) where status in ('PLANNED', 'ACTIVE');
create index trips_route_idx on trips using gist (route) where status in ('PLANNED', 'ACTIVE');
