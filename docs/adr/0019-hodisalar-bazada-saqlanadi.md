# 0019. Yuborilmagan hodisalar bazada saqlanadi

**Holat:** qabul qilingan, 2026-12-25. [0007](0007-push.md) dagi "Event Publication Registry hozircha qo'shilmadi" bandi o'rniga.

**Muammo:** "taklif qabul qilindi", "safar bekor bo'ldi" kabi xabarlar tranzaksiyadan keyin alohida oqimda yuboriladi. Server shu orada o'chsa, xabar yo'qolar, ilovasi yopiq odam o'zgarishni o'zi ochib ko'rmaguncha bilmasdi.

**Qaror:** Spring Modulith Event Publication Registry ulanadi (`spring-modulith-starter-jdbc`). Hodisa asosiy o'zgarish bilan bitta tranzaksiyada `event_publication` jadvaliga yoziladi va yuborilgach o'chadi. Ikki daqiqada yuborilmagani qolib ketgan hisoblanadi va qayta yuboriladi, ko'pi bilan uch marta. Bir soatdan eskilari o'chiriladi: push ham shuncha saqlanadi, eskirgan xabar esa odamni chalg'itadi.

**Oqibat:**

- Server yuborib, belgilab ulgurmay o'chsa, xabar ikki marta kelishi mumkin. Signal faqat ro'yxatni yangilaydi, shuning uchun zarari yo'q.
- Qolib ketgan xabar server yongach 3-4 daqiqada yetadi.
- Firebase'ning xatosi avvalgidek qayta urinilmaydi, faqat server o'chishi qoplanadi.
- Mos e'lon topilgani haqidagi signalning o'zi (`MatchFound`, `PassengerFound`) saqlanmaydi. Yangi yo'lovchi e'loni saqlanadi va qidiruv qayta bajariladi, yangi haydovchi safari esa yo'q.
