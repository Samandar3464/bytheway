# ByTheWay admin panel

React 19, TypeScript, Vite. Haydovchi arizalari (F22), shikoyatlar (F23), foydalanuvchilar (F24), safarlar, yo'lovchi e'lonlari va kelishuvlar (F25), aralashuv va jurnal (F26), sozlamalar va administratorlar (F27), bosh sahifadagi sonlar va grafik (F28).

## Ishga tushirish

Node 22.22 yoki yangiroq kerak, backend ishlab turishi kerak.

```bash
npm ci
npm run dev
```

Panel `http://localhost:5173` da ochiladi, `/api` so'rovlari `http://localhost:8081` dagi backend'ga uzatiladi. Boshqa manzil bo'lsa, `.env.example` ni `.env.local` ga nusxalab, `BACKEND_URL` ni o'zgartiring.

## Kirish

Telefon raqamingizni yozing, Telegram bot yuborgan kodni kiriting. Telefon backend'dagi `ADMIN_PHONES` da yoki odam moderator bo'lishi, bot kaliti `TELEGRAM_BOT_TOKEN` da bo'lishi kerak. Telegram o'rnatilgan kompyuterda botni shu sahifadagi havola ochadi.

## Ko'rinish

Rang va shriftlar ilovaniki bilan bir xil: `src/app/theme.css` dagi qiymatlar `mobile/lib/app/theme.dart` dan olingan, birini o'zgartirsangiz ikkinchisini ham o'zgartiring. Shrift fayllari ilovadagi fayllarning `woff2` nusxasi.

## Tekshirish

```bash
npm run lint
npm test
npm run build
```
