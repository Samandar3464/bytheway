--liquibase formatted sql

--changeset bytheway:016-admin-actions

create table admin_actions (
    id         uuid primary key,
    admin_id   uuid        not null references users (id),
    action     text        not null check (action in (
        'DRIVER_APPROVED',
        'DRIVER_REJECTED',
        'DRIVER_REVOKED',
        'USER_BLOCKED',
        'USER_UNBLOCKED',
        'PHOTO_REMOVED',
        'COMPLAINT_RESOLVED',
        'TRIP_CANCELLED',
        'RIDE_REQUEST_CANCELLED',
        'BOOKING_CANCELLED'
    )),
    target_id  uuid        not null,
    person_id  uuid references users (id),
    reason     varchar(500),
    created_at timestamptz not null
);

create index admin_actions_recent_idx on admin_actions (created_at desc, id);
create index admin_actions_person_idx on admin_actions (person_id, created_at desc);

--changeset bytheway:016-recent-ratings

create index ratings_recent_idx on ratings (created_at desc, booking_id, author_id);
