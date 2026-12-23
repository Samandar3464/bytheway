--liquibase formatted sql

--changeset bytheway:006-push-devices

create table push_devices (
    installation_id text primary key,
    user_id         uuid not null references users (id)
);

create index push_devices_user_idx on push_devices (user_id);
