--liquibase formatted sql

--changeset bytheway:001-identity
--comment: Flyway davrida yaratilgan bazada jadvallar bor, ular qayta yaratilmaydi
--preconditions onFail:MARK_RAN
--precondition-sql-check expectedResult:0 select count(*) from information_schema.tables where table_schema = current_schema() and table_name = 'users'

create table users (
    id               uuid primary key,
    telegram_subject text        not null unique,
    phone            text        not null check (phone ~ '^\+[1-9][0-9]{7,14}$'),
    name             text        not null check (length(name) between 1 and 100),
    photo_url        text,
    language         text        not null check (language in ('UZ', 'RU')),
    role             text        not null check (role in ('USER', 'ADMIN')),
    status           text        not null check (status in ('ACTIVE', 'BLOCKED')),
    created_at       timestamptz not null,
    version          bigint      not null
);

comment on column users.phone is
    'Noyob emas: raqam boshqa odamga o''tishi mumkin, shaxsni telegram_subject belgilaydi';

create table refresh_tokens (
    id         uuid primary key,
    user_id    uuid        not null references users (id),
    family_id  uuid        not null,
    token_hash text        not null unique,
    expires_at timestamptz not null,
    revoked_at timestamptz,
    version    bigint      not null
);

create index refresh_tokens_family_idx on refresh_tokens (family_id);
create index refresh_tokens_user_idx on refresh_tokens (user_id);
create index refresh_tokens_expires_idx on refresh_tokens (expires_at);

create table used_login_tokens (
    token_hash text primary key,
    used_at    timestamptz not null
);

create index used_login_tokens_used_at_idx on used_login_tokens (used_at);
