# 0005. Ochiq ilovaga yangilik WebSocket signali bilan yetadi

**Holat:** qabul qilingan, 2026-12-23

**Qaror:** ilova `/ws` ga access token bilan ulanadi. Server faqat nima o'zgarganini aytadi (`{"type":"OFFER_RECEIVED"}`), ma'lumotning o'zini ilova odatdagi API'dan oladi. STOMP ishlatilmaydi.

**Sabab:** signal yo'qolsa yoki takrorlansa ham ilova noto'g'ri holat ko'rsatmaydi, narx va telefon ikkinchi kanaldan chiqmaydi. Obuna va mavzular kerak emas, shuning uchun STOMP ortiqcha.

**Oqibat:**

- Ulanish token muddati bilan birga yopiladi, ilova yangi token bilan qayta ulanadi va holatni qayta oladi.
- Ulanishlar ro'yxati bitta server xotirasida. Ikkinchi server qo'shilsa, signal Redis orqali tarqatilishi kerak, `LiveChannel` shu joyda almashtiriladi.
- Yopiq ilovaga signal bormaydi, uning uchun push alohida qo'shiladi.
