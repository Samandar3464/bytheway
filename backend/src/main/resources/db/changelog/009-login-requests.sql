--liquibase formatted sql

--changeset bytheway:009-login-requests

create table login_requests (
    id               uuid primary key,
    phone            text        not null check (phone ~ '^\+[1-9][0-9]{7,14}$'),
    telegram_subject text,
    telegram_name    text check (length(telegram_name) between 1 and 100),
    code_hash        text,
    sent_directly    boolean     not null,
    failed_attempts  integer     not null check (failed_attempts >= 0),
    created_at       timestamptz not null,
    expires_at       timestamptz not null,
    used_at          timestamptz,
    version          bigint      not null,
    check (code_hash is null or (telegram_subject is not null and telegram_name is not null))
);

create index login_requests_phone_idx on login_requests (phone, created_at);
create index login_requests_telegram_idx on login_requests (telegram_subject, created_at);
create index login_requests_created_at_idx on login_requests (created_at);

create index users_phone_idx on users (phone);

--changeset bytheway:009-drop-used-login-tokens
--comment: Telegram Login o'rniga bot kodi keldi, uning tokenlari endi yo'q
drop table if exists used_login_tokens;
