# 0016. Bosh administrator sozlamadan, moderator paneldan

**Holat:** taklif, 2026-12-24

**Muammo:** administrator huquqi `ADMIN_PHONES` dagi telefon bilan kirganda berilardi va telefon ro'yxatdan chiqarilsa ham qaytarib olinmasdi. Hammaning huquqi bir xil edi, sozlamalar esa bazada qo'lda o'zgartirilardi.

**Qaror:**

- `ADMIN` bosh administrator: faqat telefoni `ADMIN_PHONES` da turgan odam. Ro'yxat server ishga tushganda va odam kirganda solishtiriladi, unda yo'q odam huquqini yo'qotadi.
- `MODERATOR` paneldan tayinlanadi va olinadi. U sozlamalar va administratorlardan boshqa hamma bo'limda ishlaydi.
- Huquq access tokendan emas, har so'rovda bazadan olinadi.
- Sozlamalarni paneldan yangi `settings` moduli o'zgartiradi, qiymat chegaralari `AppSettings.Setting` da turadi.

**Sabab:** bosh administratorni paneldan tayinlab bo'lmasa, o'g'irlangan panel sessiyasi bilan doimiy to'liq huquq olib bo'lmaydi va oxirgi bosh administratorni adashib o'chirib qo'yish ham mumkin emas. Bazadagi foydalanuvchi holati har so'rovda baribir o'qilardi, rol shu so'rovning o'zida keladi.

**Oqibat:**

- `ADMIN_PHONES` bo'sh yoki xato bo'lsa, server ishga tushishi bilan hamma bosh administrator huquqini yo'qotadi. Ro'yxat tuzatilgach, ular qayta kirsa, huquq qaytadi.
- Moderator yoki bosh administratorni bloklash uchun avval huquqi olinadi.
- Ro'yxat bo'yicha huquq olinishi jurnalga tushmaydi: uni panel emas, server sozlamasi bajaradi, logda soni qoladi.
