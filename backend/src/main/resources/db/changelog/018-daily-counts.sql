--liquibase formatted sql

--changeset bytheway:018-daily-counts

create index trips_recent_idx on trips (created_at desc, id);
create index ride_requests_recent_idx on ride_requests (created_at desc, id);
create index bookings_recent_idx on bookings (created_at desc, id);
