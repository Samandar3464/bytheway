--liquibase formatted sql

--changeset bytheway:002-driver
--comment: Flyway davrida yaratilgan bazada jadvallar bor, ular qayta yaratilmaydi
--preconditions onFail:MARK_RAN
--precondition-sql-check expectedResult:0 select count(*) from information_schema.tables where table_schema = current_schema() and table_name = 'driver_profiles'

create table vehicles (
    id      uuid primary key,
    model   text    not null check (length(model) between 1 and 60),
    plate   text    not null check (length(plate) between 4 and 15),
    color   text    not null check (length(color) between 1 and 30),
    seats   integer not null check (seats between 1 and 8),
    version bigint  not null
);

create table driver_profiles (
    id                uuid primary key,
    user_id           uuid        not null unique references users (id),
    vehicle_id        uuid        not null unique references vehicles (id),
    status            text        not null check (status in ('PENDING', 'APPROVED', 'REJECTED')),
    license_file      text        not null,
    registration_file text        not null,
    submitted_at      timestamptz not null,
    reviewed_at       timestamptz,
    reviewed_by       uuid references users (id),
    rejection_reason  text,
    version           bigint      not null,
    check ((status = 'REJECTED') = (rejection_reason is not null)),
    check ((status = 'PENDING') = (reviewed_at is null))
);

create index driver_profiles_queue_idx on driver_profiles (status, submitted_at);
