# 0018. Bino raqami va nomi xaritadan bazaga yuklanadi

**Holat:** qabul qilingan, 2026-12-24. [0013](0013-joy-nomi-osrm-xaritasidan.md) ni to'ldiradi.

**Muammo:** tanlangan joy faqat ko'cha nomi bilan ko'rsatilardi. Odam binoni raqami yoki undagi tashkilot (Korzinka, IT Park) bo'yicha taniydi, OSRM esa bularni bilmaydi.

**Qaror:** OSRM uchun yuklab olingan OpenStreetMap faylidan bino raqami yoki nomi bor joylar ajratiladi (`infra/map-places`) va `map_places` jadvaliga yuklanadi. Joy "ko'cha raqam, nom" ko'rinishida ataladi: nuqta turgan yoki 30 metrgacha yaqin bino olinadi, ichma-ich joylardan eng kichigi tanlanadi. Do'kon ko'pincha bitta nuqta bilan belgilanadi, shuning uchun 15 metrdagi nuqta uni o'rab turgan binodan ustun. Avtobus bekatlari hisobga olinmaydi: ular ko'pincha yo'lning narigi tomonidagi joy nomi bilan ataladi. Metro va temir yo'l bekatlari qoladi. Ko'cha binoning o'zida yozilmagan bo'lsa, avvalgidek OSRM'dan olinadi.

**Sabab:** Toshkentda 136 mingta raqamli bino va 15,6 mingta nomli joy bor, ma'lumot bepul va allaqachon serverda. Tayyor geokoderlar (Photon, Nominatim) doim ishlab turadigan alohida servis talab qiladi, bu yerda esa PostGIS'ga ikkita so'rov yetadi. Overture Maps'da nomlar ko'proq emas, joyi esa noaniqroq.

**Oqibat:**

- Hamma joyda chiqmaydi. O'lchovda Toshkent binolarining 45 foizida (markazda 65 foizida) raqam, 3 foizida nom bor edi. Yetishmagani openstreetmap.org da qo'shiladi.
- Tanlangan nuqta bino ichida bo'lmasa, 30 metrgacha yaqin qo'shni bino nomi chiqishi mumkin.
- Yangi xarita faylidan joylar qayta ajratiladi, backend uni 10 daqiqa ichida o'zi topib, jadvalni to'liq almashtiradi.
- Fayl bo'lmasa yoki hali tayyor bo'lmasa, faqat ko'cha nomi chiqadi.
- Nomlarning taxminan yarmi xaritada kirillda. O'zbekcha nomi yozilgan bo'lsa, o'sha olinadi.
