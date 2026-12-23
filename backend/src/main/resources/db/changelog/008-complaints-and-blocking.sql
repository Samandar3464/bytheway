--liquibase formatted sql

--changeset bytheway:008-complaints

create table complaints (
    id          uuid primary key,
    booking_id  uuid        not null references bookings (id),
    author_id   uuid        not null references users (id),
    accused_id  uuid        not null references users (id),
    reason      text        not null check (reason in ('NO_SHOW', 'UNSAFE_DRIVING', 'RUDE_BEHAVIOR', 'PRICE_CHANGED', 'OTHER')),
    comment     varchar(1000),
    status      text        not null check (status in ('OPEN', 'RESOLVED')),
    created_at  timestamptz not null,
    resolution  varchar(500),
    resolved_by uuid references users (id),
    resolved_at timestamptz,
    version     bigint      not null,
    unique (booking_id, author_id),
    check (author_id <> accused_id),
    check ((status = 'RESOLVED') = (resolved_at is not null and resolved_by is not null and resolution is not null))
);

create index complaints_status_idx on complaints (status, created_at);
create index complaints_accused_idx on complaints (accused_id);

--changeset bytheway:008-user-blocking

alter table users
    add column block_reason varchar(500),
    add column blocked_by uuid references users (id),
    add column blocked_at timestamptz;
