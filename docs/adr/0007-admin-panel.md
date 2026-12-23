# 0007. Admin panel backend ichidagi oddiy veb-sahifa

**Holat:** bekor qilingan, o'rniga [0008](0008-react-admin-panel.md), 2026-12-23

**Qaror:** admin panel `backend/src/main/resources/static/admin/` dagi HTML, CSS va JavaScript. Framework va yig'ish bosqichi yo'q. Uni backend `/admin/` manzilida beradi, ma'lumot `/api/v1/admin/**` dan olinadi, kirish Telegram orqali.

**Sabab:** hozir uchta oddiy ro'yxat kerak (arizalar, shikoyatlar, foydalanuvchilar) va undan bir necha odam foydalanadi. Alohida frontend loyihasi yangi vositalar, alohida joylash va CORS sozlamasini talab qilardi.

**Oqibat:**

- Sahifaning o'zi ochiq, ma'lumot esa faqat `ADMIN` huquqi bilan beriladi.
- Content-Security-Policy faqat o'zimizning skript va Telegram kirish skriptiga ruxsat beradi.
- Tokenlar brauzerning shu oynasida turadi va oyna yopilganda o'chadi.
- @BotFather'dagi Login Widget ro'yxatiga panelning to'liq manzili (`https://.../admin/`) qo'shiladi.
- Panel kattalashsa (grafiklar, ko'p forma), alohida frontend qayta ko'rib chiqiladi.
