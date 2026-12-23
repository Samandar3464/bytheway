# 0009. Telegram bot kodi bilan kirish

**Holat:** qabul qilingan, 2026-12-23. [0002](0002-telegram-orqali-kirish.md) dagi Telegram Login o'rniga. Access va refresh token qoidalari o'zgarmadi.

**Qaror:** odam telefon raqamini yozadi, botimiz unga 6 xonali kod yuboradi, kod ilovaga yoki admin panelga kiritiladi. Birinchi kirishda odam botni havola orqali ochib, **Raqamni yuborish** tugmasi bilan o'z raqamini tasdiqlaydi. Keyingi kirishlarda kod botni ochmasdan keladi.

**Sabab:** loyiha egasi oddiy bot so'ragan edi. Telegram Login esa BotFather'da `https` manzil va imzo izini talab qiladi va `localhost` da ishlamaydi.

**Himoya:**

- Kontakt faqat uni yuborgan odamniki bo'lsa (`contact.user_id`) va ilovadagi raqamga mos kelsa qabul qilinadi.
- Kod bitta kirish so'roviga bog'langan, 10 daqiqa yashaydi, 5 marta xato yozilsa yopiladi va bir marta ishlaydi. Bazada xeshi turadi.
- Botni ochmasdan bitta raqamga kuniga ko'pi bilan 10 ta kod boradi. Shundan keyin ham bot orqali kirsa bo'ladi, ya'ni begona odam raqam egasini to'sib qo'yolmaydi.

**Oqibat:**

- Telegram'i yo'q odam kira olmaydi. Bot birinchi bo'lib yoza olmaydi, shuning uchun birinchi kirishda **Start** shart.
- Backend xabarlarni `getUpdates` bilan o'zi so'rab oladi, ochiq manzil kerak emas. Telegram bir kalitga bitta shunday so'rovga ruxsat beradi: bir kalit bilan bitta server ishlaydi. Serverlar ko'paysa, webhook'ga o'tiladi.
- Bot kaliti (`TELEGRAM_BOT_TOKEN`) maxfiy va so'rov manzilida turadi, shuning uchun tarmoq xatosining asl matni logga yozilmaydi.
- Telegram rasmi endi kelmaydi, `users.photo_url` bo'sh qoladi.
