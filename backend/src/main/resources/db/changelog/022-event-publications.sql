--liquibase formatted sql

--changeset bytheway:022-event-publications

-- Tranzaksiyadan keyin yuboriladigan, lekin hali yuborilmagan hodisalar. Tuzilishi Spring Modulith'niki
-- (schemas/v2/schema-postgresql.sql). Yuborilgani darrov o'chadi, ichida faqat ID'lar bor
create table event_publication (
    id                     uuid primary key,
    listener_id            text        not null,
    event_type             text        not null,
    serialized_event       text        not null,
    publication_date       timestamptz not null,
    completion_date        timestamptz,
    status                 text,
    completion_attempts    int,
    last_resubmission_date timestamptz
);

create index event_publication_serialized_event_hash_idx on event_publication using hash (serialized_event);
create index event_publication_by_completion_date_idx on event_publication (completion_date);
