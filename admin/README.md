# ByTheWay admin panel

React 19, TypeScript, Vite. Haydovchi arizalari (F22), shikoyatlar (F23), foydalanuvchilar (F24).

## Ishga tushirish

Node 22.22 yoki yangiroq kerak, backend ishlab turishi kerak.

```bash
npm ci
npm run dev
```

Panel `http://localhost:5173` da ochiladi, `/api` so'rovlari `http://localhost:8081` dagi backend'ga uzatiladi. Boshqa manzil bo'lsa, `.env.example` ni `.env.local` ga nusxalab, `BACKEND_URL` ni o'zgartiring.

## Telegram orqali kirish

@BotFather `localhost` manzilini qabul qilmaydi, unga ochiq `https` manzil kerak. Mahalliy sinov uchun:

1. `ngrok http 5173`
2. @BotFather > Login Widget: **Redirect URI** `https://MANZIL/login`, **Trusted Origin** `https://MANZIL`.
3. Panelni `https://MANZIL` orqali oching. Telefon backend'dagi `ADMIN_PHONES` da bo'lishi kerak.

ngrok ishlab turganda backend API'si ham internetdan ochiq bo'ladi, sinovdan keyin uni to'xtating.

## Tekshirish

```bash
npm run lint
npm test
npm run build
```
