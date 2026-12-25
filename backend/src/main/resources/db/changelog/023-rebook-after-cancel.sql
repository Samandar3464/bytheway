--liquibase formatted sql

--changeset bytheway:023-rebook-after-cancel
-- Haydovchi bekor qilgan e'lon qayta ochiladi va yangi kelishuv olishi mumkin
alter table bookings drop constraint bookings_ride_request_id_key;
create unique index bookings_one_current_idx on bookings (ride_request_id) where status <> 'CANCELLED';
