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

`TELEGRAM_CLIENT_ID` @BotFather'da bot yaratib, Login Widget sozlamalaridan olinadi.
Administrator bo'ladigan odamning telefoni `ADMIN_PHONES` ga yoziladi, u keyingi kirishida administrator huquqini oladi.

## Testlar

Docker ishlab turishi kerak, testlar haqiqiy PostgreSQL'da o'tadi.

```bash
cd backend && ./gradlew check
```
