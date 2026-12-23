--liquibase formatted sql

--changeset bytheway:014-personal-details

-- Eski foydalanuvchilarda bo'sh: ilova ularni keyingi ochilishda so'raydi.
-- Yosh har yili o'zgaradi, shuning uchun tug'ilgan sana saqlanadi
alter table users add column last_name text check (length(last_name) between 1 and 100);
alter table users add column birth_date date check (birth_date >= date '1900-01-01');
