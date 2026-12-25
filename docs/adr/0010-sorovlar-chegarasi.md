# 0010. So'rovlar soni bazada sanaladi

**Holat:** qabul qilingan, 2026-12-23.

**Qaror:** kirish, e'lon va taklif so'rovlari `@RequestLimit` belgisi bilan cheklanadi. Hisob PostgreSQL'dagi `request_counts` jadvalida: har odam va amal uchun bitta qator, bitta `insert ... on conflict` buyrug'i. Kirgan odam ID'si, kirmagan odam tarmoq manzili bo'yicha sanaladi. Chegaralar `app.request-limits` da. 2026-12-25 dan moslarni qidirish, joy nomi va haydovchi hujjatlari ham shunday cheklanadi: ular server uchun eng og'ir so'rovlar.

**Sabab:** backend holatsiz bo'lishi kerak, shuning uchun hisobni xotirada saqlab bo'lmaydi. Loyihada Redis hali yo'q, hisob bitta qisqa buyruq, shuning uchun yangi servis kerak emas.

**Oqibat:**

- Chegaradan oshganda 429 va `TOO_MANY_REQUESTS` qaytadi.
- Hisob oynasi birinchi so'rovdan boshlanadi, shuning uchun ikki oyna chegarasida qisqa vaqtda ikki barobar so'rov o'tishi mumkin. Suiiste'molni to'xtatish uchun bu yetarli.
- Backend Nginx ortida turishi shart: odam manzili `X-Forwarded-For` dan olinadi va faqat ichki tarmoqdagi proksiga ishoniladi.
- Manzil va ID bir kundan keyin o'chiriladi.
