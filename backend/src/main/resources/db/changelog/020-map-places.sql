--liquibase formatted sql

--changeset bytheway:020-map-places

-- OpenStreetMap'dagi binolar va tashkilotlar, infra/map-places faylidan yuklanadi.
-- Asl manba shu fayl: jadval xarita yangilanganda to'liq almashtiriladi
create table map_places (
    osm_id       text primary key,
    area         geography(Geometry, 4326) not null,
    street       text,
    house_number text,
    name         text,
    check (house_number is not null or name is not null)
);

create index map_places_area_idx on map_places using gist (area);

-- Oxirgi yuklangan fayl, bitta qator
create table map_places_source (
    single_row       boolean primary key default true check (single_row),
    file_modified_at timestamptz not null
);
