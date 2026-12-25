# 0002. Telegram orqali kirish

**Holat:** Telegram Login qismi [0009](0009-bot-kodi-bilan-kirish.md) bilan almashtirilgan, refresh token qoidasi amalda. 2026-12-22

**Qaror:** mobil ilova Telegram Login SDK'dan ID token oladi, backend uni Telegram'ning ochiq kalitlari bilan tekshirib, o'z tokenlarini beradi: 15 daqiqalik access va 30 kunlik refresh token.

**Qayta ishlatishdan himoya:** Flutter paketi `nonce` ni hujjatlashtirmagan. Shuning uchun ID token 5 daqiqadan eski bo'lmasligi kerak va faqat bir marta qabul qilinadi (xeshi bazada saqlanadi).

**Refresh token:** har ishlatilganda almashtiriladi. Eski token qayta kelsa, o'sha kirishga tegishli barcha tokenlar bekor qilinadi. Faqat almashtirilganidan keyingi 10 daqiqa bundan mustasno (2026-12-25): yo'lda internet uzilib, javob yetib bormagan bo'lishi mumkin. Telefon yangi token oladi, yetib bormagani bekor bo'ladi. Chiqilgan yoki bloklangan kirish bu yo'l bilan qayta ochilmaydi.

**Oqibat:** Telegram'i yo'q odam ilovaga kira olmaydi.
