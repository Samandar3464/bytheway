# 0014. Haydovchining joyi kelishuvdan oldin ham ko'rinadi

**Holat:** qabul qilingan, 2026-12-24. [0012](0012-haydovchi-openstreetmap-xaritasida.md) ni kengaytiradi.

**Muammo:** yo'lovchi so'rov yuborish yoki kelgan so'rovga javob berishdan oldin haydovchi qayerda ekanini bilishi kerak. 0012 bo'yicha joylashuv faqat kelishuvdan keyin berilardi.

**Qaror:** haydovchining joyini quyidagi yo'lovchi ham ko'radi:

- e'loni shu safarga mos kelgan: `GET /api/v1/ride-requests/{id}/matches/{tripId}/driver-place`;
- shu haydovchi bilan ochiq taklifi bor: `GET /api/v1/offers/{id}/driver-place`.

Haydovchi yo'lga chiqmagan bo'lsa safar boshlanadigan joy va vaqt, chiqqan bo'lsa marshrutdagi hozirgi nuqta beriladi. Haydovchi esa taklifdagi yo'lovchining e'londa yozilgan chiqish va tushish joyini ko'radi. Yo'lovchining jonli joylashuvi yig'ilmaydi.

**Sabab:** mashina harakatda bo'lishi mumkin, shuning uchun bu sahifa ham 0012 dagi OpenStreetMap xaritasida. Yo'lovchining e'londagi nuqtalari harakatlanmaydi, ular Yandex xaritasida qoladi.

**Oqibat:**

- Haydovchining joyini endi u hali kelishmagan odamlar ham ko'radi. Doirani server cheklaydi: e'lon mos bo'lmasa yoki taklif yopilsa, joy berilmaydi va xarita yopiladi.
- Telefon raqami avvalgidek faqat kelishuvdan keyin ochiladi, joylashuv tarixi saqlanmaydi.
- OpenStreetMap plitkalariga so'rov ko'payadi, o'z plitka serverimizga ehtiyoj 0012 da yozilganidan ertaroq kelishi mumkin.
