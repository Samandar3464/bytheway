# 0015. Administrator amali jurnal bilan bir tranzaksiyada yoziladi

**Holat:** taklif, 2026-12-24

**Muammo:** administrator endi birovning safari, e'loni va kelishuvini bekor qila oladi, haydovchi ruxsatini qaytarib oladi. Kim, qachon va nega qilgani hech qayerda to'liq turmasdi: blokdan chiqarish avvalgi blok sababini ham o'chirardi.

**Qaror:** har amal `shared` dagi `AdminActed` hodisasini e'lon qiladi. Yangi `audit` moduli uni o'sha tranzaksiyaning o'zida `admin_actions` jadvaliga yozadi. Yozuvda administrator, amal turi, yozuv ID'si, odam va sabab bor.

**Sabab:** jurnalga yozilmasa, amal ham bajarilmaydi, rad etilgan amal esa jurnalda iz qoldirmaydi. Modullar `audit` ga bog'lanmaydi, `audit` esa faqat `shared` va `identity` ni biladi, shuning uchun aylanma bog'liqlik chiqmaydi. Log fayli yaramaydi: undan qidirib bo'lmaydi va u bilan amal birga saqlanmaydi.

**Oqibat:**

- Jurnal shu o'zgarishdan boshlab to'ladi, avvalgi amallar unga ko'chirilmagan.
- Dasturda jurnal yozuvini o'zgartirish yoki o'chirish yo'li yo'q. Bazaga to'g'ridan-to'g'ri kira oladigan odamdan bu himoya qilmaydi.
- Yangi amal turi qo'shilsa, `AdminAction` bilan birga bazadagi `CHECK` ham yangi changeset'da kengayadi.
- Mashinada yo'lovchi bo'lsa, administrator ham safarni bekor qilolmaydi. Ruxsatni qaytarib olish va bloklash esa bunday safarni ham yopadi.
