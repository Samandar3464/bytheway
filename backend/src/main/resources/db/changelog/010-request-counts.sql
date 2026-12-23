--liquibase formatted sql

--changeset bytheway:010-request-counts

create table request_counts (
    action            text        not null,
    caller            text        not null,
    window_started_at timestamptz not null,
    used              integer     not null check (used > 0),
    primary key (action, caller)
);

create index request_counts_window_started_at_idx on request_counts (window_started_at);
