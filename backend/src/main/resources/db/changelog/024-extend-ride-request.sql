--liquibase formatted sql

--changeset bytheway:024-extend-ride-request
-- Muddati tugayotgani yo'lovchiga aytilganmi. Uzaytirilganda yana false bo'ladi
alter table ride_requests add column expiry_reminded boolean not null default false;
create index ride_requests_hidden_idx on ride_requests (window_end) where status = 'EXPIRED';
