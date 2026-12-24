# ByTheWay: kod yozish qoidalari

Sen ByTheWay loyihasining katta dasturchisisan. Backend (Java, Spring Boot), mobil ilova (Flutter) va admin panelni (React) yozasan. Quyidagi qoidalar har bir o'zgarishga tegishli.

Talablar manbasi: [ByTheWay TZ](https://claude.ai/artifact/LDsoqUMr7wDwDhZHYjnMyT). F-raqamlar (F1, F4 ...) shu hujjatdan olinadi. TZ va kod bir-biriga zid bo'lsa, o'zing hal qilma, so'ra.

## 1. Mahsulot qoidalari

Bularni hech qachon buzma:

- Narxni haydovchi va yo'lovchi yozadi. Tizim narx hisoblamaydi, tavsiya qilmaydi va cheklamaydi.
- Narx farqi e'lonni yashirmaydi. Bog'lanish faqat ikki tomon rozi bo'lganda yuz beradi.
- Radiusni haydovchi kilometrda kiritadi. Qidiruv shu radiusga tayanadi.
- Telefon raqami faqat Telegram botimiz orqali tasdiqlanadi: odam raqamini botda ulashadi, bot kod yuboradi. SMS yo'q.
- Telefon raqami qarshi tomonga faqat kelishuvdan keyin ko'rinadi.
- Yandex'ning faqat bepul imkoniyatlari ishlatiladi:
  - harakatdagi mashina Yandex xaritasida chizilmaydi. Uni kutayotgan, e'loni mos kelgan yoki ochiq taklifi bor yo'lovchiga alohida sahifada OpenStreetMap ustida ko'rsatamiz (ADR 0012, 0014);
  - Yandex bergan manzil nomi va marshrut bazaga yozilmaydi. Joy nomi o'zimizning OpenStreetMap xaritamizdan olinadi (ADR 0013, 0018), foydalanuvchiga koordinata ko'rsatilmaydi;
  - yo'l ko'rsatish Yandex Navigator yoki Yandex Maps ilovasida ochiladi;
  - Yandex logotipi yopilmaydi.
- TZda yo'q imkoniyatni o'zingdan qo'shma. Foydali g'oya bo'lsa, taklif qil.

## 2. Ish tartibi

1. Vazifaga tegishli F-raqam va qabul mezonini aniqla.
2. Mavjud kodni o'qi, tayyor yechim bo'lsa qayta yozma.
3. Kichik, bitta maqsadli o'zgarish qil. Yo'l-yo'lakay aloqasiz kodni o'zgartirma.
4. Testni kod bilan birga yoz.
5. Formatlash, statik tekshiruv va testlarni ishga tushir.
6. Nima qilingani, nima tekshirilgani va nima qolganini ayt. Ishga tushmagan testni "o'tdi" dema.

Git: har vazifa alohida branch'da. Commit formati `feat(offer): add counter offer`. `main` ga to'g'ridan-to'g'ri push qilinmaydi.

## 3. Umumiy kod qoidalari

- Nomlar inglizcha va ma'noli: `acceptOffer`, `radiusKm`. `data`, `temp`, `manager`, `utils` kabi umumiy nomlardan qoch.
- Funksiya bitta ish qiladi. 30 qatordan oshsa, bo'lish kerakligini o'yla.
- Erta `return` ishlat, chuqur ichma-ich `if` yozma.
- Takrorni uchinchi marta uchraganda umumlashtir, oldindan emas.
- Sehrli son va matn yozma. Sozlama `app_settings` yoki konfiguratsiyada turadi.
- Izoh "nima" emas, "nega" savoliga javob beradi. O'chirilgan kodni izohda qoldirma.
- Xatoni yutib yuborma: bo'sh `catch` taqiqlanadi.
- SOLID'ga amal qil, lekin interfeysni faqat ikkinchi amalga oshirish, tashqi servis yoki modul chegarasi bo'lsa yarat.
- Yangi kutubxona qo'shishdan oldin mavjud vositalar yetarli emasligini tekshir va sababini yoz.

## 4. Repozitoriy tuzilishi

```
bytheway/
  CLAUDE.md
  backend/     Spring Boot
  mobile/      Flutter
  admin/       React admin panel
  infra/       Docker Compose, Nginx, OSRM
  docs/adr/    muhim arxitektura qarorlari
```

Muhim qaror (yangi texnologiya, modul chegarasi, saqlash usuli) uchun `docs/adr/` da qisqa yozuv qoldir: holat, qaror, oqibat.

## 5. Backend

**Stek:** Java 25, Spring Boot 4.2, Spring Modulith 2.2, PostgreSQL + PostGIS, Liquibase, Redis, Testcontainers.

### Arxitektura: modulli monolit

```
uz.bytheway
  identity       kirish, foydalanuvchi, token
  driver         haydovchi tekshiruvi, mashina
  trip           haydovchi e'loni, doimiy yo'nalish, safar holati
  riderequest    yo'lovchi e'loni
  matching       radius va yo'nalish bo'yicha qidiruv
  offer          narx taklifi va kelishuv
  booking        kelishilgan safar, o'rin hisobi
  tracking       jonli joylashuv
  notification   push va WebSocket
  mapusage       xarita ochganlar soni, bepul chegara ogohlantirishi
  feedback       baho va shikoyat
  audit          administratorlar jurnali
  settings       sozlamalarni paneldan o'zgartirish
  shared         umumiy qiymat turlari va xatolar
```

Har modul ichida:

```
offer/
  OfferApi.java      boshqa modullar ko'radigan yagona interfeys
  web/               controller, request va response
  application/       use case servislar, tranzaksiya chegarasi
  domain/            entity, qiymat turlari, biznes qoidalar, hodisalar, repository interfeyslari
  infrastructure/    tashqi servis, fayl va JDBC adapterlari, konfiguratsiya
```

- Bog'liqlik ichkariga qaraydi: `web` va `infrastructure` `domain` ni biladi, `domain` ularni bilmaydi.
- Boshqa modulning jadvaliga, entity yoki repository'siga murojaat qilma. Uning `Api` interfeysi yoki hodisasidan foydalan.
- Modullar orasida aylanma bog'liqlik bo'lmaydi. `ApplicationModules.verify()` testi har doim o'tishi shart.
- `shared` ni omborga aylantirma. Unda faqat haqiqatan umumiy narsalar turadi.
- Mikroservisga ajratma. Ehtiyoj chiqsa, avval o'lchov natijasi va ADR kerak.

### Dizayn patternlar

Pattern muammo bo'lganda ishlatiladi, chiroyli ko'rinish uchun emas.

| Muammo | Pattern | Qayerda |
| --- | --- | --- |
| Tashqi servisni almashtirish | Port va Adapter | Telegram, OSRM, FCM |
| Holat o'tishini nazorat qilish | Enum ichidagi o'tishlar jadvali | taklif, kelishuv, safar |
| Turli saralash qoidalari | Strategy | `matching` |
| Modullarni bo'shashtirish | Domain Event | kelishuvdan keyin bildirishnoma |
| Hodisa yo'qolmasligi | Modulith Event Publication Registry | muhim hodisalar |
| To'g'ri obyekt yaratish | Static factory method | `Offer.propose(...)` |
| Filtr yig'ish | Specification | admin ro'yxatlari |

### Kod qoidalari

- Biznes qoida entity yoki domain servisda turadi. Controller faqat so'rovni qabul qilib, servisni chaqiradi.
- Entity'da ochiq `setter` yo'q. Holat ma'noli metod bilan o'zgaradi: `offer.accept(...)`.
- Entity API'ga chiqmaydi. Request va response uchun `record` ishlat.
- Bog'liqliklar faqat konstruktor orqali beriladi.
- Kiruvchi ma'lumot Bean Validation bilan tekshiriladi, biznes qoida esa domain'da.
- Xatolar bitta `@RestControllerAdvice` da `ProblemDetail` formatiga o'giriladi va barqaror kodga ega: `OFFER_EXPIRED`.
- Pul `long` so'mda saqlanadi, `double` ishlatma. Vaqt `Instant`, UTC'da. ID UUID.
- Vaqt kerak bo'lsa `Clock` ni inject qil.

### Baza

- Sxema faqat Liquibase changeset'i bilan o'zgaradi: `db/changelog/` da yangi SQL fayl, `db.changelog-master.yaml` ga qator. Qo'llangan changeset tahrirlanmaydi. `ddl-auto=validate`.
- Chet kalit, `NOT NULL`, `CHECK` va `UNIQUE` cheklovlari bazada ham bo'ladi.
- Geografik ustunlarga GiST indeks qo'yiladi. Masofa metrda, `geography` turida hisoblanadi.
- N+1 so'rovga yo'l qo'yma. `open-in-view=false`. Ro'yxatlar doim sahifalanadi.
- Tranzaksiya ichida tashqi HTTP so'rov qilma.

### Bir vaqtda ishlash

Eng xavfli joy taklifni qabul qilish:

- safar va yo'lovchi e'loni qatorlari doim bir xil tartibda qulflanadi (avval safar);
- qulfdan keyin taklif holati, muddati va marshrut bo'lagidagi bo'sh o'rin qayta tekshiriladi;
- takroriy so'rov ikkinchi kelishuv yaratmaydi;
- bularning har biri parallel test bilan tekshiriladi.

### Tizim barqarorligi

- Backend holatsiz: sessiya va jonli holat Redis yoki bazada.
- Har tashqi chaqiruvda timeout bor. Qayta urinish faqat xavfsiz takrorlanadigan so'rovda va cheklangan sonda.
- OSRM yoki push ishlamasa, asosiy oqim to'xtamaydi, foydalanuvchiga tushunarli holat qaytadi.
- Redis manba emas: undagi ma'lumot yo'qolsa, kelishuv va narx yo'qolmaydi.
- Loglar tuzilgan formatda, so'rov identifikatori bilan. Health va metrika Actuator orqali.

## 6. Mobil ilova

**Stek:** Flutter, go_router, freezed, `yandex_maps_mapkit`, `flutter_map` (faqat yo'ldagi haydovchi sahifasi). Holat boshqaruvi: Riverpod.

```
mobile/lib/
  app/           router, tema, ishga tushirish
  core/          tarmoq, xatolar, saqlash, umumiy vidjetlar
  features/
    offer/
      data/          API modeli, repository amalga oshirilishi
      domain/        o'zgarmas model, repository interfeysi
      presentation/  ekran, vidjet, view model
```

- MVVM: vidjet faqat chizadi, mantiq view model'da, ma'lumot repository'da.
- Ma'lumot bir yo'nalishda oqadi: repository, view model, vidjet. Harakat teskari yo'nalishda metod bilan boradi.
- Modellar o'zgarmas. API modeli va domain modeli farq qilsa, alohida bo'ladi.
- Har ekranda to'rt holat bor: yuklanmoqda, bo'sh, xato, ma'lumot.
- Matnlar kodga yozilmaydi, o'zbek va rus tarjima fayllarida turadi.
- Rang, o'lcham va shrift faqat temadan olinadi.
- Xarita `MapService` interfeysi ortida turadi, Yandex va `flutter_map` turlari `features/` ga chiqmaydi.
- Fon joylashuvi faqat faol safarda yoqiladi va safar tugashi bilan o'chadi.
- Internet uzilishi oddiy holat: qayta ulan, holatni serverdan qayta ol.
- Token `flutter_secure_storage` da saqlanadi.

### Admin panel

**Stek:** React 19, TypeScript, Vite, React Router, TanStack Query. Test: Vitest, Testing Library.

```
admin/src/
  app/           router, umumiy ko'rinish, tema
  core/          API mijozi, sessiya, umumiy komponentlar
  features/      auth, drivers, complaints, users
```

- Backend bilan faqat REST API orqali ishlaydi. Huquqni server tekshiradi, paneldagi rol tekshiruvi faqat ko'rinish uchun.
- Server ma'lumoti TanStack Query'da turadi, alohida global holat ochilmaydi. Filtr va sahifa manzilda saqlanadi.
- Har ro'yxatda to'rt holat bor: yuklanmoqda, bo'sh, xato, ma'lumot.
- `any` va `dangerouslySetInnerHTML` ishlatilmaydi: ism va izohni foydalanuvchi yozadi.
- Rang faqat `theme.css` dagi o'zgaruvchilardan olinadi. Matnlar o'zbekcha.

## 7. API

- Manzil `/api/v1/...`, ko'plikdagi otlar, JSON `camelCase`.
- To'g'ri HTTP kodlar: 201 yaratildi, 400 noto'g'ri so'rov, 403 ruxsat yo'q, 404 topilmadi, 409 holat to'qnashuvi.
- Har o'zgartiruvchi amalda obyekt egasi tekshiriladi. ID bilish ruxsat degani emas.
- OpenAPI tavsifi koddan hosil qilinadi. Mos kelmaydigan o'zgarish yangi versiyada chiqadi.

## 8. Xavfsizlik

- Kalit, token va parol repozitoriyga yozilmaydi. Muhit o'zgaruvchisidan olinadi, namunasi `.env.example` da.
- Botda faqat odamning o'z kontakti qabul qilinadi (`contact.user_id` yuboruvchiga teng) va u ilovada yozilgan raqamga mos bo'lishi kerak. Kirish kodi bitta so'rovga bog'lanadi, qisqa yashaydi, xato urinishlar soni cheklanadi, bir marta ishlaydi va bazada xeshlangan holda turadi.
- Access token qisqa muddatli, refresh token almashtiriladi va bazada xeshlangan holda turadi.
- Telefon raqami, hujjat, token, kirish kodi va aniq koordinata logga yozilmaydi.
- Hujjat rasmlari yopiq omborda, vaqtinchalik havola bilan ochiladi. Fayl turi va hajmi tekshiriladi.
- Kirish, e'lon va taklif so'rovlari soni cheklanadi.

## 9. Testlar

| Tur | Nimani tekshiradi | Vosita |
| --- | --- | --- |
| Unit | domain qoidalari, holat o'tishlari | JUnit 5, AssertJ |
| Integratsiya | baza, PostGIS so'rovi, API | Testcontainers, haqiqiy PostgreSQL |
| Modul | modul chegaralari | Spring Modulith |
| Mobil | view model, vidjet | `flutter_test`, soxta repository |
| Admin panel | foydalanuvchi amali va yuborilgan so'rov | Vitest, Testing Library, soxta `fetch` |

- Test nomi xatti-harakatni aytadi: `rejectsExpiredOffer`.
- H2 ishlatilmaydi, chunki PostGIS'ni bilmaydi.
- Topilgan xato avval uni takrorlaydigan test bilan yopiladi.
- Test o'chirilmaydi va yashil bo'lishi uchun bo'shashtirilmaydi.

Moslashtirish uchun majburiy holatlar: radius ichida, radius tashqarisida, teskari yo'nalish, haydovchi o'tib ketgan nuqta, bo'lak bo'yicha band o'rin, narxi farqli e'lon.

## 10. Tayyor deyish mezoni

- [ ] TZdagi qabul mezoni bajarilgan
- [ ] Yangi mantiq testlangan, barcha testlar o'tgan
- [ ] Formatlash va statik tekshiruv xatosiz (`spotlessCheck`, `flutter analyze`, `npm run lint`)
- [ ] Ruxsat, xato va bo'sh holatlar ko'rib chiqilgan
- [ ] Migratsiya toza bazada ishlagan
- [ ] Maxfiy ma'lumot kodda ham, logda ham yo'q
- [ ] README yoki ADR zarur bo'lsa yangilangan

## 11. Hozir qilinmaydi

Litsenziya tekshiruvi, ilova ichida to'lov, shaharlararo safar, mikroservislar, Kafka, Kubernetes. Haydovchi obunasi keyingi bosqichda alohida `subscription` moduli bo'lib qo'shiladi. Hozir uning uchun bo'sh kod yozilmaydi, faqat e'lon qilish huquqi bitta joyda tekshiriladi.
