--liquibase formatted sql

--changeset bytheway:013-profile-photos

create table photos (
    id         uuid primary key,
    content    bytea       not null check (octet_length(content) <= 1048576),
    created_at timestamptz not null,
    version    bigint      not null
);

-- Telegram bergan eski rasm havolasi endi ishlatilmaydi, rasmni odamning o'zi yuklaydi
alter table users drop column photo_url;
alter table users add column photo_id uuid unique references photos (id);
