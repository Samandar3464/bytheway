# ByTheWay

Shahar ichida o'z yo'lida ketayotgan haydovchini yo'nalishi mos yo'lovchi bilan real vaqtda bog'laydigan xizmat.

- `backend/`: Java 25, Spring Boot
- `mobile/`: Flutter ilovasi, [ishga tushirish](mobile/README.md)
- `admin/`: React admin panel, [ishga tushirish](admin/README.md)
- `infra/`: mahalliy ishga tushirish uchun Docker Compose
- `docs/adr/`: arxitektura qarorlari
- `CLAUDE.md`: kod yozish qoidalari

## Ishga tushirish

```bash
cp infra/.env.example infra/.env   # qiymatlarni to'ldiring
docker compose -f infra/docker-compose.yml up --build
```

Backend IDE'dan ishga tushirilsa, Docker'da faqat xarita servislari kerak: `docker compose -f infra/docker-compose.yml up -d osrm map-places`. Bino raqami va tashkilot nomlari chiqishi uchun `MAP_PLACES_FILE` o'zgaruvchisiga `infra/map-data/places.geojsonl` faylining to'liq yo'lini yozing. Fayldan qolgan servislarni o'chirish shart emas. Push kaliti yo'li bu holda `FIREBASE_CREDENTIALS_FILE` o'zgaruvchisida beriladi.

API `http://localhost:8080`, hujjati `http://localhost:8080/swagger-ui.html` (faqat `SWAGGER_ENABLED=true` bo'lsa).

Birinchi ishga tushirishda O'zbekiston xaritasi yuklanadi va tayyorlanadi, bu bir necha daqiqa oladi. Shu tugaguncha safar e'lon qilish `ROUTING_UNAVAILABLE` xatosini beradi, qolgan API ishlaydi. Xaritani yangilash uchun `osrm-data` volume'ini o'chirib, qayta ishga tushiring.

`TELEGRAM_BOT_TOKEN` @BotFather'da bot yaratilganda beriladi (**API Token**). Kalit maxfiy, repozitoriyga qo'shilmaydi. Bitta kalit bilan bir vaqtda faqat bitta server ishlaydi. Usiz server ishlaydi, lekin hech kim kira olmaydi.

Bosh administratorning telefoni `ADMIN_PHONES` ga yoziladi, u keyingi kirishida huquqini oladi. Ro'yxatdan chiqarilgan odam server qayta ishga tushishi bilan huquqini yo'qotadi. Moderatorlarni bosh administrator paneldan tayinlaydi.

Yopiq ilovaga push yuborish uchun Firebase konsolidan (**Project settings > Service accounts**) kalit yuklab, repozitoriy yonidagi `bytheway-secrets/firebase-service-account.json` ga qo'ying. Boshqa papka `SECRETS_DIR` bilan beriladi. Kalit maxfiy, repozitoriyga qo'shilmaydi. Usiz server ishlaydi, push esa o'chiq bo'ladi.

## Admin panel

Docker Compose bilan `http://localhost:8090` da ochiladi: haydovchi arizalari, shikoyatlar va foydalanuvchilarni bloklash. Kirish Telegram bot kodi bilan, telefon `ADMIN_PHONES` da bo'lishi yoki odam moderator qilib tayinlangan bo'lishi kerak.

## Testlar

Docker ishlab turishi kerak, testlar haqiqiy PostgreSQL'da o'tadi.

```bash
cd backend && ./gradlew check
cd admin && npm ci && npm run lint && npm test
```

## Sozlamalarni o'zgartirish

Radius chegarasi, vaqt oynasi, taklif muddati va kutish vaqti `app_settings` jadvalida turadi. Bosh administrator ularni paneldagi "Sozlamalar" bo'limida o'zgartiradi. O'zgarish darrov kuchga kiradi, backend'ni qayta ishga tushirish kerak emas.

Eng kichik yoki eng katta radius o'zgarsa, ilovadagi surgich chegarasini ham o'zgartirish kerak (`trip_form_screen.dart`), u hozir 0,5–10 km.

`map_users_alert` (boshlang'ich qiymati 800): kuniga shuncha odam xarita ochsa, bosh administratorlarga Telegram boti xabar yozadi. Bepul Yandex xaritasining chegarasi kuniga 1 000 kishi.
