--liquibase formatted sql

--changeset bytheway:007-ratings

create table ratings (
    booking_id uuid        not null references bookings (id),
    author_id  uuid        not null references users (id),
    rated_id   uuid        not null references users (id),
    score      smallint    not null check (score between 1 and 5),
    comment    varchar(500),
    created_at timestamptz not null,
    primary key (booking_id, author_id),
    check (author_id <> rated_id)
);

create index ratings_rated_idx on ratings (rated_id) include (score);
