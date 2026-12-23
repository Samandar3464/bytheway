# ByTheWay

Shahar ichida o'z yo'lida ketayotgan haydovchini yo'nalishi mos yo'lovchi bilan real vaqtda bog'laydigan xizmat.

- `backend/`: Java 25, Spring Boot
- `mobile/`: Flutter ilovasi, [ishga tushirish](mobile/README.md)
- `infra/`: mahalliy ishga tushirish uchun Docker Compose
- `docs/adr/`: arxitektura qarorlari
- `CLAUDE.md`: kod yozish qoidalari

## Ishga tushirish

```bash
cp infra/.env.example infra/.env   # qiymatlarni to'ldiring
docker compose -f infra/docker-compose.yml up --build
```

API `http://localhost:8080`, hujjati `http://localhost:8080/swagger-ui.html` (faqat `SWAGGER_ENABLED=true` bo'lsa).

Birinchi ishga tushirishda O'zbekiston xaritasi yuklanadi va tayyorlanadi, bu bir necha daqiqa oladi. Shu tugaguncha safar e'lon qilish `ROUTING_UNAVAILABLE` xatosini beradi, qolgan API ishlaydi. Xaritani yangilash uchun `osrm-data` volume'ini o'chirib, qayta ishga tushiring.

`TELEGRAM_CLIENT_ID` @BotFather'da bot yaratib, Login Widget sozlamalaridan olinadi.
Administrator bo'ladigan odamning telefoni `ADMIN_PHONES` ga yoziladi, u keyingi kirishida administrator huquqini oladi.

## Admin panel

`http://localhost:8080/admin/`: haydovchi arizalari, shikoyatlar va foydalanuvchilarni bloklash. Kirish Telegram orqali, telefon `ADMIN_PHONES` da bo'lishi kerak. @BotFather'dagi Login Widget ro'yxatiga panel manzilini qo'shing.

## Testlar

Docker ishlab turishi kerak, testlar haqiqiy PostgreSQL'da o'tadi.

```bash
cd backend && ./gradlew check
```
