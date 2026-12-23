# 0004. Baza sxemasi Liquibase bilan boshqariladi

**Holat:** qabul qilingan, 2026-12-23

**Qaror:** Flyway o'rniga Liquibase ishlatiladi. Changeset'lar `db/changelog/` da oddiy SQL faylda yoziladi, tartibini `db.changelog-master.yaml` belgilaydi.

**Sabab:** loyiha egasining tanlovi. SQL formati saqlandi, chunki PostGIS turlari va qisman indekslar XML yoki YAML'da baribir SQL bilan yoziladi.

**Oqibat:**

- Dastlabki uchta changeset jadval allaqachon bor bo'lsa bajarilmaydi, faqat bajarilgan deb belgilanadi. Shu sababli Flyway bilan yaratilgan baza ma'lumoti bilan saqlanadi. Yangi changeset'larga bu shart qo'yilmaydi.
- Eski bazada `flyway_schema_history` jadvali qoladi, uni hech narsa o'qimaydi.
- Liquibase 5 FSL-1.1-ALv2 litsenziyasida. U ilova ichida ishlatishga ruxsat beradi, Liquibase'ga raqobatchi mahsulot qilishni taqiqlaydi.
- Liquibase o'z serveriga foydalanish statistikasini yuboradi. U `spring.liquibase.analytics-enabled: false` bilan o'chirilgan.
