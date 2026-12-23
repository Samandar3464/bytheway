--liquibase formatted sql

--changeset bytheway:011-app-settings

create table app_settings (
    name  text    primary key,
    value numeric not null check (value > 0)
);

insert into app_settings (name, value) values
    ('driver_radius_default_km', 1),
    ('driver_radius_min_km', 0.5),
    ('driver_radius_max_km', 10),
    ('time_window_minutes', 10),
    ('offer_planned_trip_minutes', 5),
    ('offer_active_trip_minutes', 1),
    ('no_show_wait_minutes', 3);
