# 0008. Admin panel alohida React loyiha

**Holat:** qabul qilingan, 2026-12-23. [0007](0007-admin-panel.md) o'rniga.

**Qaror:** admin panel `admin/` papkasidagi alohida frontend loyiha: React 19, TypeScript, Vite, React Router, TanStack Query. O'z Nginx konteynerida beriladi, Nginx `/api/` so'rovlarini backend'ga uzatadi.

**Sabab:** loyiha egasi alohida React loyihani tanladi va TZ shunga moslandi. Natijada panelning ko'rinishi, chiqarish vaqti va xavfsizlik sarlavhalari backend kodiga bog'lanmaydi.

**Oqibat:**

- Brauzer uchun panel va API bitta manzilda, shuning uchun backend'da CORS ochilmaydi.
- Backend'dan statik sahifa va uning xavfsizlik zanjiri olib tashlandi, `/api/v1/admin/**` o'zgarmadi.
- Content-Security-Policy endi `admin/nginx.conf.template` da turadi.
- Telegram kirish sahifasining aynan manzilini tekshiradi, shuning uchun kirish faqat `/login` da. @BotFather'ga `https://.../login` yoziladi.
- UI kutubxonasi qo'shilmadi, uchta ro'yxat uchun oddiy CSS yetarli.
- TypeScript 6 da qoldirildi: `typescript-eslint` hali 7 ni qo'llamaydi.
- Tokenlar brauzerning shu oynasida turadi va oyna yopilganda o'chadi.
