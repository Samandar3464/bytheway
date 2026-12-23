# 0011. Profil rasmi bazada turadi

**Holat:** qabul qilingan, 2026-12-23.

**Qaror:** server yuklangan rasmni qayta chizadi va 512x512 piksellik JPEG qilib `photos` jadvalida saqlaydi. Har yangi rasm yangi tasodifiy ID oladi, eskisi o'chiriladi. Rasm `GET /api/v1/photos/{id}` orqali faqat ilovaga kirgan odamga beriladi. ID ism ko'rinadigan joylarda ism bilan birga keladi.

**Sabab:**

- Bitta rasm bir necha o'n kilobayt. Baza uni foydalanuvchi qatori bilan bitta tranzaksiyada almashtiradi, egasiz fayl qolmaydi, zaxira nusxaga ham o'zi tushadi. Haydovchi hujjatlari katta, shuning uchun ular fayl omborida qoladi.
- Telefon suratga olingan joyni faylga yozib qo'yadi. Rasmni begonalar ko'rgani uchun bu ma'lumot serverda olib tashlanadi, ilovaga ishonib bo'lmaydi.
- Java'ning o'zi rasmning EXIF'dagi burilishini hisobga olmaydi va rasm yonboshlab qoladi. Buni kichik `thumbnailator` kutubxonasi bajaradi.

**Oqibat:**

- Rasm o'zgarmaydi, shuning uchun ilova uni keshlaydi.
- 16 megapikseldan katta rasm ochilmaydi: bir nechtasi server xotirasini to'ldirib qo'yishi mumkin.
- Foydalanuvchilar yuz minglab bo'lsa, rasmlar S3 mos omborga ko'chiriladi. ID va manzil o'zgarmaydi.
