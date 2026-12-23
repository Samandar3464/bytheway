--liquibase formatted sql

--changeset bytheway:012-map-usage

create table map_openings (
    day     date not null,
    user_id uuid not null references users (id),
    primary key (day, user_id)
);

create table map_usage_alerts (
    day date primary key
);

insert into app_settings (name, value) values ('map_users_alert', 800);
