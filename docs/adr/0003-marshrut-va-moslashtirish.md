# 0003. Marshrut hisobi OSRM'da, moslashtirish PostGIS'da

**Holat:** qabul qilingan, 2026-12-23

**Qaror:** haydovchi marshruti e'lon qilinganda OSRM'da bir marta hisoblanadi va `trips.route` ustunida saqlanadi. Mos safarlar PostGIS so'rovi bilan topiladi, tartibi esa `matching` modulidagi og'irliklar bilan aniqlanadi.

**Sabab:** moslashtirish uchun marshrut bazada turishi kerak, Yandex marshrutini saqlash esa bepul shartlarga zid. PostGIS radius va yo'nalishni indeks bilan tekshiradi.

**Oqibat:**

- Entity'da geografik ustunlar uchun `hibernate-spatial` qo'shildi. Uning versiyasini Spring Boot boshqaradi.
- OSRM jonli tirbandlikni bilmaydi. Vaqt `app.trip.traffic` koeffitsiyentlari bilan tuzatiladi, ular hozircha taxminiy.
- Sozlamalar hozir konfiguratsiyada. `app_settings` jadvali ularni o'zgartiradigan admin panel bilan birga qo'shiladi.
- Safarning o'z radiusini indeks bilmaydi, shuning uchun so'rov avval eng katta radius bo'yicha qisqartiradi.
- OSRM ishlamasa, faqat yangi safar e'lon qilib bo'lmaydi.
