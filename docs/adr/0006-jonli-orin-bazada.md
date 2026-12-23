# 0006. Yo'ldagi safarning o'rni bazada, koordinatasiz saqlanadi

**Holat:** taklif qilingan, 2026-12-23. TZda bu ma'lumot Redis'da deb yozilgan.

**Qaror:** haydovchi joylashuvi kelganda koordinata saqlanmaydi. U marshrutga tushiriladi va `trip_positions` jadvaliga faqat marshrutning o'tilgan ulushi yoziladi. Safar yopilganda qator o'chadi.

**Sabab:** yo'ldagi moslashtirish PostGIS so'rovining ichida shu qiymatni ishlatadi, Redis'dagi qiymatni esa so'rovga qo'shib bo'lmaydi. Yetib kelish vaqti va masofasi uchun ham shu ulush yetarli. Koordinata saqlanmagani uchun joylashuv tarixini tozalash ham kerak emas.

**Oqibat:**

- Har faol safar 5 soniyada bitta qatorni yangilaydi. Jadval alohida, shuning uchun kelishuvdagi safar qulfi bilan to'qnashmaydi.
- Masofa marshrut bo'ylab hisoblanadi, haydovchi yo'ldan chetga chiqsa taxminiy bo'ladi.
- Yuklama oshib ketsa yoki ikkinchi server kerak bo'lsa, Redis qayta ko'rib chiqiladi.
