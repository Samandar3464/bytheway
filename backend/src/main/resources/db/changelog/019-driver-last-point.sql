--liquibase formatted sql

--changeset bytheway:019-driver-last-point

-- Faqat oxirgi nuqta: har xabar eskisining ustiga yoziladi, safar yopilganda qator bilan o'chadi.
-- Bu ustun bo'yicha qidirilmaydi, shuning uchun har 5 soniyada yangilanadigan indeks qo'yilmagan.
-- Birinchi GPS xabarigacha bo'sh turadi.
alter table trip_positions add column last_point geography(Point, 4326);
