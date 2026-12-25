# 0013. Joy nomi o'zimizning OSRM xaritamizdan olinadi

**Holat:** qabul qilingan, 2026-12-24

**Muammo:** tanlangan nuqta koordinata bilan ko'rsatilardi, odam uni o'qiy olmaydi. Yandex bergan manzil nomini bazaga yozib bo'lmaydi, qidiruv va geokodlash esa MapKit'ning [to'liq versiyasiga](https://yandex.com/maps-api/products/mapkit) kiradi, bepul shartlarida ko'rsatilmagan. OpenStreetMap'ning umumiy Nominatim serveri butun ilovaga [sekundiga bitta so'rovga](https://operations.osmfoundation.org/policies/nominatim/) ruxsat beradi.

**Qaror:** nom marshrut hisoblab turgan OSRM'dan, `nearest` so'rovi bilan olinadi: 300 metr ichidagi eng yaqin nomli ko'cha. Backend uni `POST /api/v1/place-names` orqali beradi. Nom bazaga yozilmaydi, har safar nuqtadan topiladi.

**Sabab:** yangi servis ham, pul ham kerak emas. Toshkentdagi 200 nuqtali to'rda 88,5 foiziga nom topildi, bitta so'rov o'rtacha 2,2 ms.

**Oqibat:**

- Bu aniq manzil emas: uy raqami va mo'ljal (bozor, metro) yo'q, faqat ko'cha.
- Taxminan har to'qqizinchi nuqtada nom topilmaydi, u yerda "Xaritada belgilangan joy" yoziladi. OSRM ishlamasa, bazadan topilgan nom `complete: false` bilan qaytadi, ilova uni eslab qolmaydi va keyin yana so'raydi (2026-12-25).
- Nomlarning 16 foizi xaritada kirillda yozilgan, ular o'zgartirilmay ko'rsatiladi.
- Mo'ljal yoki uy raqami kerak bo'lsa, `PlaceNames` ortiga o'z geokoderimiz (masalan, Photon) qo'yiladi.
- Xarita sahifasida "© OpenStreetMap" manbasi ko'rsatiladi.
