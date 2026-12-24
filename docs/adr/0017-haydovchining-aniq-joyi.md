# 0017. Haydovchining oxirgi aniq nuqtasi saqlanadi

**Holat:** qabul qilingan, 2026-12-24. [0006](0006-jonli-orin-bazada.md) dagi "koordinata saqlanmaydi" qarorini o'zgartiradi, [0012](0012-haydovchi-openstreetmap-xaritasida.md) va [0014](0014-haydovchi-joyi-kelishuvdan-oldin.md) ni to'ldiradi.

**Muammo:** xaritada mashina marshrut chizig'idagi taxminiy nuqtada turardi. Haydovchi boshqa ko'chaga burilsa, yo'lovchi buni ko'rmasdi.

**Qaror:** `trip_positions` jadvalida haydovchining oxirgi GPS nuqtasi ham saqlanadi (`last_point`). Har yangi xabar eskisining ustiga yoziladi, safar yopilganda qator o'chadi. Aniq nuqtani kelishgan va kutayotgan, e'loni mos kelgan yoki ochiq taklifi bor yo'lovchi ko'radi. Birinchi GPS xabarigacha marshrut boshi ko'rsatiladi.

**Sabab:** nuqta shu qatorni yangilaydigan so'rovning o'zida yoziladi, qo'shimcha so'rov ham, yangi vosita ham kerak emas.

**Oqibat:**

- Yurilgan yo'l tarixi avvalgidek yig'ilmaydi: har safarda bittadan ko'p nuqta bo'lmaydi. Koordinata logga yozilmaydi.
- Yo'ldagi haydovchining aniq joyini hali kelishmagan, lekin e'loni mos kelgan odam ham ko'radi. Bu loyiha egasining tanlovi.
- Moslashtirish, masofa va yetib kelish vaqti marshrutning o'tilgan ulushidan hisoblanadi. Haydovchi yo'ldan chiqsa, ular taxminiy bo'ladi, xaritadagi joy esa aniq.
- Xarita ochiq turganda ilova har 5 soniyada so'rov yuboradi.
