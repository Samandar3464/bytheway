--liquibase formatted sql

--changeset bytheway:015-listing-templates

-- Eski yozuvlarda o'rin soni saqlanmagan, haydovchi uni e'lon qilishda o'zi tanlaydi
alter table saved_routes add column seats integer not null default 1 check (seats between 1 and 8);

create table saved_requests (
    id               uuid primary key,
    passenger_id     uuid                   not null references users (id),
    name             text                   not null check (length(name) between 1 and 60),
    pickup_point     geography(Point, 4326) not null,
    dropoff_point    geography(Point, 4326) not null,
    party_size       integer                not null check (party_size between 1 and 8),
    price_per_person bigint                 not null check (price_per_person >= 0),
    created_at       timestamptz            not null
);

create index saved_requests_passenger_idx on saved_requests (passenger_id, created_at desc);
