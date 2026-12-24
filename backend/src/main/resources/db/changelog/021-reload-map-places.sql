--liquibase formatted sql

--changeset bytheway:021-reload-map-places

-- Bekatlar endi mo'ljal emas. Fayl o'zgarmagani uchun joylar aks holda qayta yuklanmaydi
delete from map_places_source;
